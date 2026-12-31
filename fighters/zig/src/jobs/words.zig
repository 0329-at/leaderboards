const std = @import("std");
const kit = @import("kit.zig");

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
    var total: u32 = 0;
    var entries = counts.iterator();
    while (entries.next()) |entry| {
        const count = entry.value_ptr.*;
        total +%= kit.fnv(entry.key_ptr.*) *% count *% count;
        gpa.free(entry.key_ptr.*);
    }
    return total ^ counts.count();
}
