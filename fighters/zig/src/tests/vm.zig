const testing = @import("std").testing;
const run = @import("../jobs/vm.zig").run;

test "vm gives the known answers" {
    try testing.expectEqual(0xdda98940, try run(testing.allocator, 1, 50));
    try testing.expectEqual(0x7d1037e7, try run(testing.allocator, 9, 50));
    try testing.expectEqual(0x65ab6881, try run(testing.allocator, 2026, 50));
}
