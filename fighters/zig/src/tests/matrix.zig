const testing = @import("std").testing;
const run = @import("../jobs/matrix.zig").run;

test "matrix gives the known answers" {
    try testing.expectEqual(0x1937b450, try run(testing.allocator, 1, 8));
    try testing.expectEqual(0x3716b440, try run(testing.allocator, 9, 8));
    try testing.expectEqual(0x26c7cb53, try run(testing.allocator, 2026, 8));
}
