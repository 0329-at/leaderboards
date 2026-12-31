const testing = @import("std").testing;
const run = @import("../jobs/trees.zig").run;

test "trees gives the known answers" {
    try testing.expectEqual(0x1675ebf7, try run(testing.allocator, 1, 4, 2));
    try testing.expectEqual(0x176ad8af, try run(testing.allocator, 9, 4, 2));
    try testing.expectEqual(0xa72148fc, try run(testing.allocator, 2026, 4, 2));
}
