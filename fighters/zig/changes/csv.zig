const std = @import("std");
const Dice = @import("kit.zig").Dice;

const City = enum { cairo, lima, oslo, tokyo };

fn cell(out: *std.Io.Writer, text: []const u8) !void {
    if (std.mem.findAny(u8, text, "\",\n") == null) return out.writeAll(text);
    try out.writeByte('"');
    for (text) |c| try out.splatByteAll(c, if (c == '"') 2 else 1);
    try out.writeByte('"');
}

fn table(out: *std.Io.Writer, dice: *Dice, n: u32) !void {
    try out.writeAll("city,note,amount\n");
    for (0..n) |_| {
        const city: City = @fromBackingInt(@intCast(dice.roll() >> 30));
        const quoted = dice.roll() >> 31 == 1;
        var letters: [2][6]u8 = undefined;
        var buffer: [16]u8 = undefined;
        var note: []const u8 = dice.word(&letters[0]);
        if (quoted) note = try std.fmt.bufPrint(&buffer, "{s}, \"{s}\"", .{ note, dice.word(&letters[1]) });
        try cell(out, @tagName(city));
        try out.writeByte(',');
        try cell(out, note);
        const amount = dice.roll() >> 20;
        if (dice.roll() >> 29 == 0) try out.writeAll(",n/a\n") else try out.print(",{d}\n", .{amount});
    }
}

/// The standard library has no CSV. This reads one cell at a time into `buffer`.
const Reader = struct {
    text: []const u8,
    at: usize = 0,
    buffer: [64]u8 = undefined,

    fn next(r: *Reader) ?[]const u8 {
        if (r.at == r.text.len) return null;
        var len: usize = 0;
        var quoted = false;
        while (r.at < r.text.len) {
            const c = r.text[r.at];
            r.at += 1;
            if (c == '"') {
                quoted = !quoted;
                // A second quote right after the first stands for one quote.
                if (!quoted or r.at < 2 or r.text[r.at - 2] != '"') continue;
            } else if (!quoted and (c == ',' or c == '\n')) break;
            r.buffer[len] = c;
            len += 1;
        }
        return r.buffer[0..len];
    }
};

pub fn run(gpa: std.mem.Allocator, seed: u32, n: u32) !u32 {
    var dice = Dice{ .x = seed };
    var text: std.Io.Writer.Allocating = .init(gpa);
    defer text.deinit();
    try table(&text.writer, &dice, n);
    var sums: std.EnumArray(City, u32) = .initFill(0);
    var rows = Reader{ .text = text.written() };
    for (0..3) |_| _ = rows.next();
    var bad: std.ArrayList(u32) = .empty;
    defer bad.deinit(gpa);
    var number: u32 = 1;
    while (rows.next()) |name| : (number += 1) {
        const city = std.meta.stringToEnum(City, name) orelse return error.UnknownCity;
        const note = rows.next() orelse return error.ShortRow;
        const len: u32 = @intCast(note.len);
        const amount = rows.next() orelse return error.ShortRow;
        const value = std.fmt.parseInt(u32, amount, 10) catch {
            try bad.append(gpa, number);
            continue;
        };
        sums.getPtr(city).* += value + len;
    }
    var total: u32 = 0;
    for (sums.values) |sum| total = total *% 31 +% sum;
    for (bad.items) |row| total = total *% 31 +% row;
    return total;
}
