const std = @import("std");
const kit = @import("kit.zig");

const Entry = struct {
    word: []const u8,
    count: u32,

    fn before(_: void, a: Entry, b: Entry) bool {
        return if (a.count == b.count) std.mem.lessThan(u8, a.word, b.word) else a.count > b.count;
    }
};

pub fn run(gpa: std.mem.Allocator, seed: u32, n: u32) !u32 {
    var dice = kit.Dice{ .x = seed };
    var counts = std.StringHashMap(u32).init(gpa);
    defer counts.deinit();
    for (0..n) |_| {
        var letters: [6]u8 = undefined;
        const word = dice.word(&letters);
        const slot = try counts.getOrPut(word);
        if (!slot.found_existing) {
            slot.key_ptr.* = try gpa.dupe(u8, word);
            slot.value_ptr.* = 0;
        }
        slot.value_ptr.* += 1;
    }
    const ranked = try gpa.alloc(Entry, counts.count());
    defer gpa.free(ranked);
    var entries = counts.iterator();
    for (ranked) |*slot| {
        const entry = entries.next().?;
        slot.* = .{ .word = entry.key_ptr.*, .count = entry.value_ptr.* };
    }
    std.mem.sort(Entry, ranked, {}, Entry.before);
    var total: u32 = 0;
    for (ranked[0..@min(10, ranked.len)]) |entry| total = total *% 31 +% kit.fnv(entry.word) +% entry.count;
    for (ranked) |entry| gpa.free(entry.word);
    return total;
}
