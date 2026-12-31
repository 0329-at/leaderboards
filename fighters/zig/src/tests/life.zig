const testing = @import("std").testing;
const run = @import("../jobs/life.zig").run;

test "life gives the known answers" {
    try testing.expectEqual(0x63ecb126, try run(testing.allocator, 1, 16, 4));
    try testing.expectEqual(0x0d6b5feb, try run(testing.allocator, 9, 16, 4));
    try testing.expectEqual(0xcf00c721, try run(testing.allocator, 2026, 16, 4));
}
