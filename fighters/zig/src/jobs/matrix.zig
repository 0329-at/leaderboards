const std = @import("std");
const Dice = @import("kit.zig").Dice;

fn square(gpa: std.mem.Allocator, dice: *Dice, n: usize) ![]f64 {
    const cells = try gpa.alloc(f64, n * n);
    for (cells) |*cell| cell.* = @floatFromInt((dice.roll() >> 8) % 1000);
    return cells;
}

pub fn run(gpa: std.mem.Allocator, seed: u32, n: usize) !u32 {
    var dice = Dice{ .x = seed };
    const a = try square(gpa, &dice, n);
    defer gpa.free(a);
    const b = try square(gpa, &dice, n);
    defer gpa.free(b);
    const turned = try gpa.alloc(f64, n * n);
    defer gpa.free(turned);
    for (0..n) |i| {
        for (0..n) |j| turned[j * n + i] = b[i * n + j];
    }
    var total: u32 = 0;
    for (0..n) |i| {
        for (0..n) |j| {
            var cell: f64 = 0;
            for (a[i * n ..][0..n], turned[j * n ..][0..n]) |p, q| cell += p * q;
            total = total *% 31 +% @as(u32, @intFromFloat(cell));
        }
    }
    return total;
}
