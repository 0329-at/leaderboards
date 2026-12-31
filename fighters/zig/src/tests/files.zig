const testing = @import("std").testing;
const run = @import("../jobs/files.zig").run;

test "files gives the known answers" {
    try testing.expectEqual(0x8540c784, try run(testing.allocator, testing.io, 1, 20));
    try testing.expectEqual(0x49280aa7, try run(testing.allocator, testing.io, 9, 20));
    try testing.expectEqual(0xf8275eee, try run(testing.allocator, testing.io, 2026, 20));
}
