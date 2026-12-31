const std = @import("std");
const Dice = @import("kit.zig").Dice;

const Road = struct { to: u32, cost: u32 };

const Stop = struct {
    far: u32,
    at: u32,

    fn order(_: void, a: Stop, b: Stop) std.math.Order {
        return std.math.order(a.far, b.far);
    }
};

pub fn run(gpa: std.mem.Allocator, seed: u32, n: u32) !u32 {
    var dice = Dice{ .x = seed };
    const roads = try gpa.alloc([5]Road, n);
    defer gpa.free(roads);
    for (roads, 1..) |*out, i| {
        for (out[0..4]) |*road| road.* = .{ .to = dice.roll() % n, .cost = 1 + (dice.roll() >> 24) };
        out[4] = .{ .to = @intCast(i % n), .cost = 200 };
    }
    const best = try gpa.alloc(u32, n);
    defer gpa.free(best);
    @memset(best, std.math.maxInt(u32));
    best[0] = 0;
    var queue: std.PriorityQueue(Stop, void, Stop.order) = .empty;
    defer queue.deinit(gpa);
    try queue.push(gpa, .{ .far = 0, .at = 0 });
    while (queue.pop()) |stop| {
        if (stop.far > best[stop.at]) continue;
        for (roads[stop.at]) |road| {
            const far = stop.far + road.cost;
            if (far < best[road.to]) {
                best[road.to] = far;
                try queue.push(gpa, .{ .far = far, .at = road.to });
            }
        }
    }
    var total: u32 = 0;
    for (best) |far| total = total *% 31 +% far;
    return total;
}
