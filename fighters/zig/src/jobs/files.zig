const std = @import("std");
const kit = @import("kit.zig");

const path = "chore.txt";

fn write(io: std.Io, buffer: []u8, dice: *kit.Dice, n: u32) !void {
    const file = try std.Io.Dir.cwd().createFile(io, path, .{});
    defer file.close(io);
    var out = file.writer(io, buffer);
    for (0..n) |_| {
        var letters: [6]u8 = undefined;
        try out.interface.print("{s}\n", .{dice.word(&letters)});
    }
    try out.interface.flush();
}

pub fn run(gpa: std.mem.Allocator, io: std.Io, seed: u32, n: u32) !u32 {
    const buffer = try gpa.alloc(u8, 4096);
    defer gpa.free(buffer);
    var dice = kit.Dice{ .x = seed };
    try write(io, buffer, &dice, n);
    const file = try std.Io.Dir.cwd().openFile(io, path, .{});
    var total: u32 = 0;
    var in = file.reader(io, buffer);
    while (try in.interface.takeDelimiter('\n')) |line| total = total *% 31 +% kit.fnv(line);
    file.close(io);
    try std.Io.Dir.cwd().deleteFile(io, path);
    return total;
}
