const testing = @import("std").testing;
const run = @import("../jobs/markdown.zig").run;

test "markdown gives the known answers" {
    try testing.expectEqual(0xadd0e289, try run(testing.allocator, 1, 40));
    try testing.expectEqual(0xcea4829b, try run(testing.allocator, 9, 40));
    try testing.expectEqual(0x2030048c, try run(testing.allocator, 2026, 40));
}
