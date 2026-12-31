const testing = @import("std").testing;
const run = @import("../jobs/sort.zig").run;

test "sort gives the known answers" {
    try testing.expectEqual(0x4469fb69, try run(testing.allocator, 1, 100));
    try testing.expectEqual(0xf1ab87d8, try run(testing.allocator, 9, 100));
    try testing.expectEqual(0xd0eca2f6, try run(testing.allocator, 2026, 100));
}
