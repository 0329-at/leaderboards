const testing = @import("std").testing;
const run = @import("../jobs/route.zig").run;

test "route gives the known answers" {
    try testing.expectEqual(0x0121baa8, try run(testing.allocator, 1, 50));
    try testing.expectEqual(0x40d3c8e8, try run(testing.allocator, 9, 50));
    try testing.expectEqual(0x5f766293, try run(testing.allocator, 2026, 50));
}
