const testing = @import("std").testing;
const run = @import("../jobs/json.zig").run;

test "json gives the known answers" {
    try testing.expectEqual(0xf791ede3, try run(testing.allocator, 1, 20));
    try testing.expectEqual(0x3b2fa895, try run(testing.allocator, 9, 20));
    try testing.expectEqual(0x23ed4cba, try run(testing.allocator, 2026, 20));
}
