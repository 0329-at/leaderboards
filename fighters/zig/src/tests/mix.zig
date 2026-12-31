const testing = @import("std").testing;
const run = @import("../jobs/mix.zig").run;

test "mix gives the known answers" {
    try testing.expectEqual(0x18d7f22c, run(1, 50));
    try testing.expectEqual(0xa3033a3c, run(9, 50));
    try testing.expectEqual(0x8ba33c0d, run(2026, 50));
}
