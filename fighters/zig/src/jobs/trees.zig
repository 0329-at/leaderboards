const std = @import("std");
const next = @import("kit.zig").next;

const Node = struct {
    left: ?*Node = null,
    right: ?*Node = null,
    value: u32,

    fn make(gpa: std.mem.Allocator, depth: u32, x: u32) !*Node {
        const node = try gpa.create(Node);
        node.* = .{ .value = x };
        if (depth > 0) {
            node.left = try make(gpa, depth - 1, next(x));
            node.right = try make(gpa, depth - 1, next(x) +% 1);
        }
        return node;
    }

    fn sum(node: *const Node) u32 {
        const left = node.left orelse return node.value;
        return (left.sum() *% 31 ^ node.right.?.sum()) +% node.value;
    }

    fn drop(node: *Node, gpa: std.mem.Allocator) void {
        if (node.left) |left| left.drop(gpa);
        if (node.right) |right| right.drop(gpa);
        gpa.destroy(node);
    }
};

pub fn run(gpa: std.mem.Allocator, seed: u32, depth: u32, rounds: u32) !u32 {
    const kept = try Node.make(gpa, depth, seed);
    defer kept.drop(gpa);
    var total: u32 = 0;
    for (0..rounds) |r| {
        const tree = try Node.make(gpa, depth, seed +% @as(u32, @intCast(r)));
        defer tree.drop(gpa);
        total = total *% 33 +% tree.sum();
    }
    return total ^ kept.sum();
}
