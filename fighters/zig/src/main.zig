const std = @import("std");
const jobs = @import("jobs.zig");

pub fn main(init: std.process.Init) !void {
    var in_buffer: [1024]u8 = undefined;
    var out_buffer: [1024]u8 = undefined;
    var in = std.Io.File.stdin().readerStreaming(init.io, &in_buffer);
    var out = std.Io.File.stdout().writerStreaming(init.io, &out_buffer);
    while (try in.interface.takeDelimiter('\n')) |line| {
        var parts = std.mem.splitScalar(u8, line, ' ');
        const job = std.meta.stringToEnum(jobs.Job, parts.first()) orelse return error.UnknownJob;
        var n: [3]u32 = @splat(0);
        var i: usize = 0;
        while (parts.next()) |text| : (i += 1) n[i] = try std.fmt.parseInt(u32, text, 10);
        try out.interface.print("{x:0>8}\n", .{try jobs.run(init.gpa, init.io, job, n)});
        try out.interface.flush();
    }
}

test {
    _ = @import("tests/all.zig");
}
