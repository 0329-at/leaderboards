const std = @import("std");
const kit = @import("kit.zig");
const Writer = std.Io.Writer;

fn phrase(out: *Writer, dice: *kit.Dice) !void {
    const n = 3 + (dice.roll() >> 29);
    for (0..n) |i| {
        var letters: [6]u8 = undefined;
        if (i > 0) try out.writeByte(' ');
        switch (dice.roll() >> 28) {
            0 => try out.print("**{s}**", .{dice.word(&letters)}),
            1 => try out.print("`{s}`", .{dice.word(&letters)}),
            2 => try out.writeByte('<'),
            3 => try out.writeByte('&'),
            else => try out.writeAll(dice.word(&letters)),
        }
    }
}

fn document(out: *Writer, dice: *kit.Dice, blocks: u32) !void {
    for (0..blocks) |i| {
        if (i > 0) try out.writeByte('\n');
        switch (dice.roll() >> 29) {
            0 => {
                try out.splatByteAll('#', 1 + (dice.roll() >> 30) % 3);
                try out.writeByte(' ');
            },
            1...3 => try out.writeAll("- "),
            4 => continue,
            5 => {
                for (0..2 + (dice.roll() >> 31)) |_| {
                    try out.writeAll("| ");
                    try phrase(out, dice);
                    try out.writeByte(' ');
                }
                try out.writeByte('|');
                continue;
            },
            else => {},
        }
        try phrase(out, dice);
    }
}

fn inlines(out: *Writer, text: []const u8) !void {
    var bold = false;
    var code = false;
    var at: usize = 0;
    while (at < text.len) : (at += 1) {
        if (std.mem.startsWith(u8, text[at..], "**")) {
            bold = !bold;
            try out.writeAll(if (bold) "<b>" else "</b>");
            at += 1;
        } else switch (text[at]) {
            '`' => {
                code = !code;
                try out.writeAll(if (code) "<code>" else "</code>");
            },
            '<' => try out.writeAll("&lt;"),
            '&' => try out.writeAll("&amp;"),
            else => |c| try out.writeByte(c),
        }
    }
}

fn render(out: *Writer, text: []const u8) !void {
    var inside: ?[]const u8 = null;
    var lines = std.mem.splitScalar(u8, text, '\n');
    while (lines.next()) |line| {
        const item = std.mem.startsWith(u8, line, "- ");
        const row = std.mem.startsWith(u8, line, "| ");
        const around: ?[]const u8 = if (item) "ul" else if (row) "table" else null;
        if (!std.meta.eql(around, inside)) {
            if (inside) |tag| try out.print("</{s}>\n", .{tag});
            if (around) |tag| try out.print("<{s}>\n", .{tag});
            inside = around;
        }
        if (item) {
            try out.writeAll("<li>");
            try inlines(out, line[2..]);
            try out.writeAll("</li>\n");
        } else if (row) {
            try out.writeAll("<tr>");
            var cells = std.mem.splitSequence(u8, line[2 .. line.len - 2], " | ");
            while (cells.next()) |cell| {
                try out.writeAll("<td>");
                try inlines(out, cell);
                try out.writeAll("</td>");
            }
            try out.writeAll("</tr>\n");
        } else if (std.mem.startsWith(u8, line, "#")) {
            const level = std.mem.findScalar(u8, line, ' ') orelse line.len;
            try out.print("<h{d}>", .{level});
            try inlines(out, line[@min(level + 1, line.len)..]);
            try out.print("</h{d}>\n", .{level});
        } else if (line.len > 0) {
            try out.writeAll("<p>");
            try inlines(out, line);
            try out.writeAll("</p>\n");
        }
    }
    if (inside) |tag| try out.print("</{s}>\n", .{tag});
}

pub fn run(gpa: std.mem.Allocator, seed: u32, blocks: u32) !u32 {
    var dice = kit.Dice{ .x = seed };
    var text: Writer.Allocating = .init(gpa);
    defer text.deinit();
    try document(&text.writer, &dice, blocks);
    var html: Writer.Allocating = .init(gpa);
    defer html.deinit();
    try render(&html.writer, text.written());
    return kit.fnv(html.written());
}
