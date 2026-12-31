const testing = @import("std").testing;
const run = @import("../jobs/words.zig").run;

test "words gives the known answers" {
    try testing.expectEqual(0x2cf3dbba, try run(testing.allocator, 1, 100));
    try testing.expectEqual(0xb3284208, try run(testing.allocator, 9, 100));
    try testing.expectEqual(0xd96834a6, try run(testing.allocator, 2026, 100));
}
