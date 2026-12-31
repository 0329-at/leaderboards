const std = @import("std");
const Dice = @import("kit.zig").Dice;

fn sheet(gpa: std.mem.Allocator, dice: *Dice, terms: u32) ![]u8 {
    var text: std.Io.Writer.Allocating = .init(gpa);
    errdefer text.deinit();
    const out = &text.writer;
    var open: u32 = 0;
    for (0..terms) |i| {
        if (i > 0) try out.print(" {c} ", .{"+-*/"[dice.roll() >> 28 & 3]});
        if (dice.roll() >> 30 == 0 and open < 8) {
            try out.writeByte('(');
            open += 1;
        }
        const value = dice.roll();
        if (value >> 28 == 0) try out.writeByte('x') else try out.print("{d}", .{value >> 8 & 65535});
        if (dice.roll() >> 30 == 0 and open > 0) {
            try out.writeByte(')');
            open -= 1;
        }
    }
    try out.splatByteAll(')', open);
    return text.toOwnedSlice();
}

const Error = error{DivisionByZero};

const Parser = struct {
    text: []const u8,
    at: usize = 0,
    x: u32,

    /// Skips blanks and returns the next byte, or 0 at the end.
    fn peek(p: *Parser) u8 {
        while (p.at < p.text.len and p.text[p.at] == ' ') p.at += 1;
        return if (p.at < p.text.len) p.text[p.at] else 0;
    }

    fn factor(p: *Parser) Error!u32 {
        switch (p.peek()) {
            'x' => {
                p.at += 1;
                return p.x;
            },
            '(' => {
                p.at += 1;
                const value = try p.expression();
                _ = p.peek();
                p.at += 1;
                return value;
            },
            else => {
                var value: u32 = 0;
                while (p.at < p.text.len and std.ascii.isDigit(p.text[p.at])) : (p.at += 1) value = value * 10 + (p.text[p.at] - '0');
                return value;
            },
        }
    }

    fn term(p: *Parser) Error!u32 {
        var value = try p.factor();
        while (true) {
            switch (p.peek()) {
                '*' => {
                    p.at += 1;
                    value *%= try p.factor();
                },
                '/' => {
                    p.at += 1;
                    value = try std.math.divTrunc(u32, value, try p.factor());
                },
                else => return value,
            }
        }
    }

    fn expression(p: *Parser) Error!u32 {
        var value = try p.term();
        while (true) {
            switch (p.peek()) {
                '+' => {
                    p.at += 1;
                    value +%= try p.term();
                },
                '-' => {
                    p.at += 1;
                    value -%= try p.term();
                },
                else => return value,
            }
        }
    }
};

pub fn run(gpa: std.mem.Allocator, seed: u32, terms: u32, rounds: u32) !u32 {
    var dice = Dice{ .x = seed };
    const text = try sheet(gpa, &dice, terms);
    defer gpa.free(text);
    var total: u32 = 0;
    for (0..rounds) |r| {
        var parser = Parser{ .text = text, .x = seed +% @as(u32, @intCast(r)) };
        total = total *% 33 +% (parser.expression() catch 57005);
    }
    return total;
}
