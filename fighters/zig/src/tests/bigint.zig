const testing = @import("std").testing;
const run = @import("../jobs/bigint.zig").run;

test "bigint gives the known answers" {
    try testing.expectEqual(0xb8b10f3d, try run(testing.allocator, 1, 5, 2));
    try testing.expectEqual(0x0821646c, try run(testing.allocator, 9, 5, 2));
    try testing.expectEqual(0x9079bbb2, try run(testing.allocator, 2026, 5, 2));
}
