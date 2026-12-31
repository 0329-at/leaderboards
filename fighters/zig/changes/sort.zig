const std = @import("std");
const Dice = @import("kit.zig").Dice;

const Record = struct {
    key: u32,
    id: u32,

    fn before(_: void, a: Record, b: Record) bool {
        return if (a.key == b.key) a.id > b.id else a.key < b.key;
    }
};

pub fn run(gpa: std.mem.Allocator, seed: u32, n: u32) !u32 {
    var dice = Dice{ .x = seed };
    const records = try gpa.alloc(Record, n);
    defer gpa.free(records);
    for (records, 0..) |*record, id| record.* = .{ .key = dice.roll() >> 20, .id = @intCast(id) };
    std.mem.sort(Record, records, {}, Record.before);
    var total: u32 = 0;
    for (records) |record| total = total *% 31 +% (record.id ^ record.key);
    return total;
}
