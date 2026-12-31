const testing = @import("std").testing;
const run = @import("../jobs/sieve.zig").run;

test "sieve gives the known answers" {
    try testing.expectEqual(0x0e64703d, try run(testing.allocator, 1, 1000));
    try testing.expectEqual(0xbe299b54, try run(testing.allocator, 9, 1000));
    try testing.expectEqual(0x6be20e43, try run(testing.allocator, 2026, 1000));
}
