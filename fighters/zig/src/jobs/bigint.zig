const std = @import("std");
const kit = @import("kit.zig");
const Big = std.math.big.int.Managed;

fn product(gpa: std.mem.Allocator, dice: *kit.Dice, n: u32) !Big {
    var out = try Big.initSet(gpa, 1);
    errdefer out.deinit();
    var by = try Big.init(gpa);
    defer by.deinit();
    for (0..n) |_| {
        try by.set(dice.roll() | 1);
        try out.mul(&out, &by);
    }
    return out;
}

pub fn run(gpa: std.mem.Allocator, seed: u32, n: u32, rounds: u32) !u32 {
    var dice = kit.Dice{ .x = seed };
    var total: u32 = 0;
    for (0..rounds) |_| {
        var a = try product(gpa, &dice, n);
        defer a.deinit();
        var b = try product(gpa, &dice, n);
        defer b.deinit();
        try b.addScalar(&b, 1);
        try a.mul(&a, &b);
        const text = try a.toString(gpa, 10, .lower);
        defer gpa.free(text);
        total = total *% 31 +% kit.fnv(text);
    }
    return total;
}
