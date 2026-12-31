const std = @import("std");

pub fn run(gpa: std.mem.Allocator, seed: u32, n: u32) !u32 {
    const crossed = try gpa.alloc(bool, n + seed % 1000 + 1);
    defer gpa.free(crossed);
    @memset(crossed, false);
    var total: u32 = 0;
    for (2..crossed.len) |i| {
        if (crossed[i]) continue;
        total = total *% 31 +% @as(u32, @intCast(i));
        var k = i * i;
        while (k <= crossed.len) : (k += i) crossed[k] = true;
    }
    return total;
}
