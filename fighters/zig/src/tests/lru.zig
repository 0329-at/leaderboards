const testing = @import("std").testing;
const run = @import("../jobs/lru.zig").run;

test "lru gives the known answers" {
    try testing.expectEqual(0xf352ff62, try run(testing.allocator, 1, 10, 200));
    try testing.expectEqual(0x8b90ff8e, try run(testing.allocator, 9, 10, 200));
    try testing.expectEqual(0x72c6d165, try run(testing.allocator, 2026, 10, 200));
}
