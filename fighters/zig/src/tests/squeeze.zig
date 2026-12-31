const testing = @import("std").testing;
const run = @import("../jobs/squeeze.zig").run;

test "squeeze gives the known answers" {
    try testing.expectEqual(0x49bb9b88, try run(testing.allocator, 1, 200));
    try testing.expectEqual(0x5bc7375a, try run(testing.allocator, 9, 200));
    try testing.expectEqual(0x42df79ba, try run(testing.allocator, 2026, 200));
}
