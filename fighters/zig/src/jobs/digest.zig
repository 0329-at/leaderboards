const std = @import("std");
const Dice = @import("kit.zig").Dice;
const Sha256 = std.crypto.hash.sha2.Sha256;

pub fn run(gpa: std.mem.Allocator, seed: u32, n: u32, rounds: u32) !u32 {
    var dice = Dice{ .x = seed };
    const data = try gpa.alloc(u8, n);
    defer gpa.free(data);
    for (data) |*byte| byte.* = @intCast(dice.roll() >> 24);
    var hash: [Sha256.digest_length]u8 = undefined;
    Sha256.hash(data, &hash, .{});
    for (0..rounds) |_| Sha256.hash(&hash, &hash, .{});
    return std.mem.readInt(u32, hash[0..4], .big);
}
