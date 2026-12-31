const testing = @import("std").testing;
const run = @import("../jobs/csv.zig").run;

test "csv gives the known answers" {
    try testing.expectEqual(0x1ab336bb, try run(testing.allocator, 1, 20));
    try testing.expectEqual(0x0bbafe57, try run(testing.allocator, 9, 20));
    try testing.expectEqual(0x17b9509d, try run(testing.allocator, 2026, 20));
}
