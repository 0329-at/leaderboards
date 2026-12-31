const testing = @import("std").testing;
const run = @import("../jobs/nbody.zig").run;

/// The last digit may differ between processors.
fn near(got: u32, want: u32) !void {
    try testing.expect(@max(got, want) - @min(got, want) <= 1);
}

test "nbody gives the known answers" {
    try near(run(1, 10), 0x00347cb1);
    try near(run(9, 10), 0x0034cda5);
    try near(run(2026, 10), 0x0037d10c);
}
