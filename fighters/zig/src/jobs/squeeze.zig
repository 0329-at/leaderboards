const std = @import("std");
const kit = @import("kit.zig");

const Node = struct {
    count: u32,
    id: u32,
    children: ?[2]*const Node = null,

    fn order(_: void, a: *const Node, b: *const Node) std.math.Order {
        return std.math.order(a.count, b.count).differ() orelse std.math.order(a.id, b.id);
    }
};

const Code = struct { bits: u32 = 0, size: u5 = 0 };

fn plant(arena: std.mem.Allocator, data: []const u8) !*const Node {
    var counts: [256]u32 = @splat(0);
    for (data) |byte| counts[byte] += 1;
    var open: std.PriorityQueue(*const Node, void, Node.order) = .empty;
    for (counts, 0..) |count, id| {
        if (count == 0) continue;
        const node = try arena.create(Node);
        node.* = .{ .count = count, .id = @intCast(id) };
        try open.push(arena, node);
    }
    var id: u32 = 256;
    while (true) : (id += 1) {
        const left = open.pop().?;
        const right = open.pop() orelse return left;
        const node = try arena.create(Node);
        node.* = .{ .count = left.count + right.count, .id = id, .children = .{ left, right } };
        try open.push(arena, node);
    }
}

fn codes(node: *const Node, bits: u32, size: u5, table: *[256]Code) void {
    const children = node.children orelse {
        table[node.id] = .{ .bits = bits, .size = size };
        return;
    };
    codes(children[0], bits << 1, size + 1, table);
    codes(children[1], bits << 1 | 1, size + 1, table);
}

const Packed = struct { bytes: []const u8, bits: u32 };

fn pack(arena: std.mem.Allocator, data: []const u8, table: *const [256]Code) !Packed {
    var out: std.ArrayList(u8) = .empty;
    var hold: u32 = 0;
    var held: u5 = 0;
    var total: u32 = 0;
    for (data) |byte| {
        const code = table[byte];
        hold = hold << code.size | code.bits;
        held += code.size;
        total += code.size;
        while (held >= 8) {
            held -= 8;
            try out.append(arena, @truncate(hold >> held));
        }
    }
    if (held > 0) try out.append(arena, @truncate(hold << (8 - held)));
    return .{ .bytes = out.items, .bits = total };
}

fn unpack(arena: std.mem.Allocator, from: Packed, tree: *const Node) ![]const u8 {
    var out: std.ArrayList(u8) = .empty;
    var node = tree;
    for (0..from.bits) |i| {
        if (node.children) |children| node = children[from.bytes[i >> 3] >> @intCast(7 - (i & 7)) & 1];
        if (node.children == null) {
            try out.append(arena, @intCast(node.id));
            node = tree;
        }
    }
    return out.items;
}

pub fn run(gpa: std.mem.Allocator, seed: u32, n: u32) !u32 {
    var arena_state = std.heap.ArenaAllocator.init(gpa);
    defer arena_state.deinit();
    const arena = arena_state.allocator();
    var dice = kit.Dice{ .x = seed };
    const data = try arena.alloc(u8, n);
    for (data) |*byte| {
        const x = dice.roll();
        byte.* = @intCast((x & dice.roll()) >> 28);
    }
    const tree = try plant(arena, data);
    var table: [256]Code = @splat(.{});
    codes(tree, 0, 0, &table);
    const small = try pack(arena, data, &table);
    if (!std.mem.eql(u8, try unpack(arena, small, tree), data)) return 0;
    return kit.fnv(small.bytes) ^ small.bits;
}
