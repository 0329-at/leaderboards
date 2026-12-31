const std = @import("std");
const kit = @import("kit.zig");

const Shape = struct {
    hit: *const fn (*Shape, u32) u32,
    state: u32,

    fn add(s: *Shape, x: u32) u32 {
        s.state +%= x;
        return s.state >> 3;
    }

    fn scale(s: *Shape, x: u32) u32 {
        s.state = (s.state ^ x) *% 31;
        return s.state >> 5;
    }

    fn turn(s: *Shape, x: u32) u32 {
        s.state = std.math.rotl(u32, s.state, 5) +% x;
        return s.state;
    }

    fn count(s: *Shape, x: u32) u32 {
        s.state +%= 1;
        return s.state *% x;
    }

    fn mix(s: *Shape, x: u32) u32 {
        s.state = (s.state +% x) ^ (s.state >> 7);
        return s.state >> 1;
    }
};

const kinds = [_]*const fn (*Shape, u32) u32{ Shape.add, Shape.scale, Shape.turn, Shape.count, Shape.mix };

pub fn run(gpa: std.mem.Allocator, seed: u32, steps: u32) !u32 {
    var dice = kit.Dice{ .x = seed };
    var all: [1024]*Shape = undefined;
    for (&all) |*slot| {
        const x = dice.roll();
        slot.* = try gpa.create(Shape);
        slot.*.* = .{ .hit = kinds[x % 5], .state = x };
    }
    var x = dice.x;
    for (0..steps) |_| {
        const shape = all[x >> 12 & 1023];
        x = kit.next(x) ^ shape.hit(shape, x);
    }
    for (all) |shape| {
        x = x *% 33 +% shape.hit(shape, 1);
        gpa.destroy(shape);
    }
    return x;
}
