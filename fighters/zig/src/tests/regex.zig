const testing = @import("std").testing;
const run = @import("../jobs/regex.zig").run;

test "regex gives the known answers" {
    try testing.expectEqual(0x87205c18, try run(testing.allocator, 1, 50));
    try testing.expectEqual(0x6b5d1a4e, try run(testing.allocator, 9, 50));
    try testing.expectEqual(0x09eb6b7f, try run(testing.allocator, 2026, 50));
}
