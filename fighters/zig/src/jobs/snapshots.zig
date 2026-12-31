const std = @import("std");
const Dice = @import("kit.zig").Dice;

const Node = struct {
    key: u32,
    left: ?*const Node = null,
    right: ?*const Node = null,
};

/// Returns a new tree and leaves the old one as it was.
fn insert(arena: std.mem.Allocator, tree: ?*const Node, key: u32) !*const Node {
    if (tree) |old| if (old.key == key) return old;
    const node = try arena.create(Node);
    node.* = if (tree) |old| old.* else .{ .key = key };
    if (key < node.key) node.left = try insert(arena, node.left, key);
    if (key > node.key) node.right = try insert(arena, node.right, key);
    return node;
}

pub fn run(gpa: std.mem.Allocator, seed: u32, n: u32) !u32 {
    // Versions share nodes, so they are all freed together.
    var arena_state = std.heap.ArenaAllocator.init(gpa);
    defer arena_state.deinit();
    const arena = arena_state.allocator();
    var dice = Dice{ .x = seed };
    const versions = try arena.alloc(?*const Node, n);
    var tree: ?*const Node = null;
    for (versions) |*version| {
        tree = try insert(arena, tree, dice.roll() >> 12);
        version.* = tree;
    }
    var total: u32 = 0;
    for (0..n) |_| {
        var at = versions[dice.roll() % n];
        const key = dice.roll() >> 12;
        var last: u32 = 0;
        while (at) |node| {
            last = node.key;
            if (last == key) break;
            at = if (key < last) node.left else node.right;
        }
        total = total *% 31 +% last;
    }
    return total;
}
