const testing = @import("std").testing;
const run = @import("../jobs/digest.zig").run;

test "digest gives the known answers" {
    try testing.expectEqual(0x096af1d8, try run(testing.allocator, 1, 100, 3));
    try testing.expectEqual(0x26031f4c, try run(testing.allocator, 9, 100, 3));
    try testing.expectEqual(0xe3742221, try run(testing.allocator, 2026, 100, 3));
}
