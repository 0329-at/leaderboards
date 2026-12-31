const testing = @import("std").testing;
const run = @import("../jobs/base64.zig").run;

test "base64 gives the known answers" {
    try testing.expectEqual(0x591991d7, try run(testing.allocator, 1, 100));
    try testing.expectEqual(0xf282c169, try run(testing.allocator, 9, 100));
    try testing.expectEqual(0x0cf7e580, try run(testing.allocator, 2026, 100));
}
