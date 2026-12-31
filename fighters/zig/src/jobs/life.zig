const std = @import("std");
const Dice = @import("kit.zig").Dice;

fn step(grid: []const u8, out: []u8, size: usize) void {
    for (0..size) |y| {
        const above = grid[(y + size - 1) % size * size ..][0..size];
        const row = grid[y * size ..][0..size];
        const below = grid[(y + 1) % size * size ..][0..size];
        for (0..size) |x| {
            const left = if (x > 0) x - 1 else size - 1;
            const right = if (x + 1 < size) x + 1 else 0;
            const near = above[left] + above[x] + above[right] + row[left] + row[right] + below[left] + below[x] + below[right];
            out[y * size + x] = @intFromBool(near == 3 or near == 2 and row[x] == 1);
        }
    }
}

pub fn run(gpa: std.mem.Allocator, seed: u32, size: usize, rounds: u32) !u32 {
    var dice = Dice{ .x = seed };
    var grid = try gpa.alloc(u8, size * size);
    defer gpa.free(grid);
    var after = try gpa.alloc(u8, size * size);
    defer gpa.free(after);
    for (grid) |*cell| cell.* = @intFromBool(dice.roll() >> 30 == 0);
    for (0..rounds) |_| {
        step(grid, after, size);
        std.mem.swap([]u8, &grid, &after);
    }
    var total: u32 = 0;
    for (grid) |cell| total = total *% 31 +% cell;
    return total;
}
