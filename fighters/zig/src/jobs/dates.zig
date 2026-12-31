const std = @import("std");
const kit = @import("kit.zig");
const epoch = std.time.epoch;

fn write(buffer: []u8, days: u32) ![]const u8 {
    const date = (epoch.EpochDay{ .day = days }).calculateYearDay();
    const at = date.calculateMonthDay();
    return std.fmt.bufPrint(buffer, "{d}-{d:0>2}-{d:0>2}", .{ date.year, at.month.numeric(), at.day_index + 1 });
}

/// The standard library turns days into dates, but not dates into days.
fn read(text: []const u8) !u32 {
    var parts = std.mem.splitScalar(u8, text, '-');
    const year = try std.fmt.parseInt(epoch.Year, parts.first(), 10);
    const month = try std.fmt.parseInt(u4, parts.next() orelse "", 10);
    var days = try std.fmt.parseInt(u32, parts.next() orelse "", 10) - 1;
    for (epoch.epoch_year..year) |y| days += epoch.getDaysInYear(@intCast(y));
    for (1..month) |m| days += epoch.getDaysInMonth(year, @fromBackingInt(@intCast(m)));
    return days;
}

pub fn run(seed: u32, n: u32) !u32 {
    var dice = kit.Dice{ .x = seed };
    var total: u32 = 0;
    for (0..n) |_| {
        const days = dice.roll() % 40000;
        var buffer: [32]u8 = undefined;
        const text = try write(&buffer, days);
        if (try read(text) != days) return 0;
        const tail = try std.fmt.bufPrint(buffer[text.len..], " {d}", .{(days + 3) % 7 + 1});
        total = total *% 31 +% kit.fnv(buffer[0 .. text.len + tail.len]);
    }
    return total;
}
