const std = @import("std");
const pcre2 = @import("pcre2");
const Dice = @import("kit.zig").Dice;

const pattern = "[a-z]+[0-9]+@[a-z]+\\.(com|org|net)";

fn letter(out: *std.Io.Writer, dice: *Dice, n: u32) !void {
    for (0..n) |i| {
        var letters: [6]u8 = undefined;
        if (i > 0) try out.writeByte(' ');
        const kind = dice.roll() >> 30;
        try out.writeAll(dice.word(&letters));
        if (kind == 0 or kind == 2) try out.print("{d}", .{dice.roll() >> 20 & 255});
        if (kind == 3) continue;
        try out.print("@{s}.", .{dice.word(&letters)});
        try out.writeAll(if (kind == 2) "xyz" else ([_][]const u8{ "com", "org", "net" })[dice.roll() % 3]);
    }
}

pub fn run(gpa: std.mem.Allocator, seed: u32, n: u32) !u32 {
    var dice = Dice{ .x = seed };
    var text: std.Io.Writer.Allocating = .init(gpa);
    defer text.deinit();
    try letter(&text.writer, &dice, n);

    var problem: c_int = 0;
    var where: usize = 0;
    const address = pcre2.pcre2_compile_8(pattern, pattern.len, 0, &problem, &where, null) orelse return error.BadPattern;
    defer pcre2.pcre2_code_free_8(address);
    _ = pcre2.pcre2_jit_compile_8(address, pcre2.PCRE2_JIT_COMPLETE);
    const match = pcre2.pcre2_match_data_create_from_pattern_8(address, null) orelse return error.OutOfMemory;
    defer pcre2.pcre2_match_data_free_8(match);

    const subject = text.written();
    const range = pcre2.pcre2_get_ovector_pointer_8(match);
    var total: u32 = 0;
    var at: usize = 0;
    while (pcre2.pcre2_match_8(address, subject.ptr, subject.len, at, 0, match, null) > 0) {
        at = range[1];
        total = total *% 31 +% @as(u32, @intCast(at));
    }
    return total;
}
