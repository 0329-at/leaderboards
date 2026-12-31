const testing = @import("std").testing;
const run = @import("../jobs/snapshots.zig").run;

test "snapshots gives the known answers" {
    try testing.expectEqual(0xe171b969, try run(testing.allocator, 1, 50));
    try testing.expectEqual(0x099ec980, try run(testing.allocator, 9, 50));
    try testing.expectEqual(0x1c7081bd, try run(testing.allocator, 2026, 50));
}
