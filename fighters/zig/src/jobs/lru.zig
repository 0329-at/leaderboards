const std = @import("std");
const Dice = @import("kit.zig").Dice;

const Entry = struct {
    key: u32,
    value: u32,
    node: std.DoublyLinkedList.Node = .{},

    fn of(node: *std.DoublyLinkedList.Node) *Entry {
        return @fieldParentPtr("node", node);
    }
};

const Cache = struct {
    gpa: std.mem.Allocator,
    room: u32,
    entries: std.AutoHashMap(u32, *Entry),
    /// Oldest first.
    order: std.DoublyLinkedList = .{},

    fn init(gpa: std.mem.Allocator, room: u32) Cache {
        return .{ .gpa = gpa, .room = room, .entries = .init(gpa) };
    }

    fn deinit(cache: *Cache) void {
        while (cache.order.popFirst()) |node| cache.gpa.destroy(Entry.of(node));
        cache.entries.deinit();
    }

    fn get(cache: *Cache, key: u32) ?u32 {
        const entry = cache.entries.get(key) orelse return null;
        cache.order.remove(&entry.node);
        cache.order.append(&entry.node);
        return entry.value;
    }

    fn put(cache: *Cache, key: u32, value: u32) !void {
        if (cache.entries.count() == cache.room) {
            const oldest = Entry.of(cache.order.popFirst().?);
            _ = cache.entries.remove(oldest.key);
            cache.gpa.destroy(oldest);
        }
        const entry = try cache.gpa.create(Entry);
        entry.* = .{ .key = key, .value = value };
        cache.order.append(&entry.node);
        try cache.entries.put(key, entry);
    }
};

pub fn run(gpa: std.mem.Allocator, seed: u32, room: u32, steps: u32) !u32 {
    var dice = Dice{ .x = seed };
    var cache = Cache.init(gpa, room);
    defer cache.deinit();
    var total: u32 = 0;
    for (0..steps) |_| {
        const x = dice.roll();
        const key = (x >> 8) % (room * 2);
        const value = cache.get(key);
        if (value == null) try cache.put(key, x);
        total = total *% 31 +% (value orelse 1);
    }
    return total;
}
