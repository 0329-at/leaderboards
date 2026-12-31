const testing = @import("std").testing;
const run = @import("../jobs/shapes.zig").run;

test "shapes gives the known answers" {
    try testing.expectEqual(0xe1c9c808, try run(testing.allocator, 1, 2000));
    try testing.expectEqual(0xf7de4a34, try run(testing.allocator, 9, 2000));
    try testing.expectEqual(0x76c67dff, try run(testing.allocator, 2026, 2000));
}
