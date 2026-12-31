const testing = @import("std").testing;
const run = @import("../jobs/parse.zig").run;

test "parse gives the known answers" {
    try testing.expectEqual(0x918887bd, try run(testing.allocator, 1, 50, 2));
    try testing.expectEqual(0x2f8d9551, try run(testing.allocator, 9, 50, 2));
    try testing.expectEqual(0x8cbe556f, try run(testing.allocator, 2026, 50, 2));
}
