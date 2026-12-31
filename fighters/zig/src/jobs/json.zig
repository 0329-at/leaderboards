const std = @import("std");
const Dice = @import("kit.zig").Dice;

const Person = struct {
    id: u32,
    name: []const u8,
    score: u32,
    good: bool,
    tags: []const []const u8,
};

fn word(arena: std.mem.Allocator, dice: *Dice) ![]const u8 {
    var letters: [6]u8 = undefined;
    return arena.dupe(u8, dice.word(&letters));
}

fn person(arena: std.mem.Allocator, dice: *Dice, id: usize) !Person {
    const name = try word(arena, dice);
    const score = dice.roll() >> 12;
    const good = dice.roll() >> 31 == 1;
    const tags = try arena.alloc([]const u8, dice.roll() >> 30);
    for (tags) |*tag| tag.* = try word(arena, dice);
    return .{ .id = @intCast(id), .name = name, .score = score, .good = good, .tags = tags };
}

pub fn run(gpa: std.mem.Allocator, seed: u32, n: u32) !u32 {
    var arena_state = std.heap.ArenaAllocator.init(gpa);
    defer arena_state.deinit();
    const arena = arena_state.allocator();
    var dice = Dice{ .x = seed };
    const people = try arena.alloc(Person, n);
    for (people, 0..) |*p, id| p.* = try person(arena, &dice, id);
    const text = try std.json.Stringify.valueAlloc(arena, people, .{});
    var total: u32 = 0;
    for (try std.json.parseFromSliceLeaky([]Person, arena, text, .{})) |p| {
        total = total *% 31 +% p.id +% @as(u32, @intCast(p.name.len + p.tags.len)) +% if (p.good) p.score else 0;
    }
    return total;
}
