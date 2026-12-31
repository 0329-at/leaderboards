const std = @import("std");
const Dice = @import("kit.zig").Dice;

const Body = struct { x: f64 = 0, y: f64 = 0, z: f64 = 0, vx: f64 = 0, vy: f64 = 0, vz: f64 = 0, mass: f64 };

const sun = 4 * std.math.pi * std.math.pi;

fn advance(bodies: []Body) void {
    for (bodies, 1..) |*a, i| {
        for (bodies[i..]) |*b| {
            const x = a.x - b.x;
            const y = a.y - b.y;
            const z = a.z - b.z;
            const near = x * x + y * y + z * z;
            const pull = 0.01 / (near * @sqrt(near));
            const p = b.mass * pull;
            const q = a.mass * pull;
            a.vx -= x * p;
            a.vy -= y * p;
            a.vz -= z * p;
            b.vx += x * q;
            b.vy += y * q;
            b.vz += z * q;
        }
    }
    for (bodies) |*b| {
        b.x += b.vx * 0.01;
        b.y += b.vy * 0.01;
        b.z += b.vz * 0.01;
    }
}

fn energy(bodies: []const Body) f64 {
    var total: f64 = 0;
    for (bodies, 1..) |a, i| {
        total += a.mass * (a.vx * a.vx + a.vy * a.vy + a.vz * a.vz) / 2;
        for (bodies[i..]) |b| {
            const x = a.x - b.x;
            const y = a.y - b.y;
            const z = a.z - b.z;
            total -= a.mass * b.mass / @sqrt(x * x + y * y + z * z);
        }
    }
    return total;
}

pub fn run(seed: u32, steps: u32) u32 {
    var dice = Dice{ .x = seed };
    var bodies: [5]Body = @splat(.{ .mass = sun });
    for (bodies[1..], 1..) |*body, n| {
        const i: f64 = @floatFromInt(n);
        const far = 3 * i + @as(f64, @floatFromInt(dice.roll() >> 24)) / 256;
        body.* = .{ .x = far, .z = far / 16, .vy = @sqrt(sun / far), .mass = sun / (1000 * i) };
    }
    for (0..steps) |_| advance(&bodies);
    return @intFromFloat(@abs(energy(&bodies)) * 1e7 + 0.5);
}
