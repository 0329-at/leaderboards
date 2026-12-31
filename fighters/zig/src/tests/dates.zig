const testing = @import("std").testing;
const run = @import("../jobs/dates.zig").run;

test "dates gives the known answers" {
    try testing.expectEqual(0xcf77366d, try run(1, 20));
    try testing.expectEqual(0x10e41e19, try run(9, 20));
    try testing.expectEqual(0x02a64521, try run(2026, 20));
}
