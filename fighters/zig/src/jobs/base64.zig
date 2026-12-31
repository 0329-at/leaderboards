const std = @import("std");
const kit = @import("kit.zig");
const base64 = std.base64.standard;

pub fn run(gpa: std.mem.Allocator, seed: u32, n: u32) !u32 {
    var dice = kit.Dice{ .x = seed };
    const data = try gpa.alloc(u8, n);
    defer gpa.free(data);
    for (data) |*byte| byte.* = @intCast(dice.roll() >> 24);
    const text = try gpa.alloc(u8, base64.Encoder.calcSize(n));
    defer gpa.free(text);
    _ = base64.Encoder.encode(text, data);
    const back = try gpa.alloc(u8, try base64.Decoder.calcSizeForSlice(text));
    defer gpa.free(back);
    try base64.Decoder.decode(back, text);
    return if (std.mem.eql(u8, back, data)) kit.fnv(text) else 0;
}
