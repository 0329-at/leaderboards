const std = @import("std");

const program =
    \\get 0 push 1664525 mul push 1013904223 add set 0
    \\get 0 push 13 shr push 255 and set 2
    \\get 2 load get 0 xor push 5 rot get 2 store
    \\get 1 get 2 load add set 1
    \\get 3 push 4294967295 add set 3
    \\get 3 jump 0 halt
;

const Op = union(enum) {
    push: u32,
    get: u32,
    set: u32,
    load,
    store,
    add,
    mul,
    xor,
    @"and",
    shr,
    rot,
    jump: u32,
    halt,
};

fn assemble(gpa: std.mem.Allocator, text: []const u8) ![]Op {
    var code: std.ArrayList(Op) = .empty;
    errdefer code.deinit(gpa);
    var tokens = std.mem.tokenizeAny(u8, text, " \n");
    while (tokens.next()) |name| {
        const tag = std.meta.stringToEnum(std.meta.Tag(Op), name) orelse return error.UnknownInstruction;
        try code.append(gpa, switch (tag) {
            inline .push, .get, .set, .jump => |t| @unionInit(Op, @tagName(t), try std.fmt.parseInt(u32, tokens.next() orelse "", 10)),
            inline else => |t| @unionInit(Op, @tagName(t), {}),
        });
    }
    return code.toOwnedSlice(gpa);
}

fn execute(code: []const Op, start: [4]u32) u32 {
    var slots = start;
    var memory: [256]u32 = @splat(0);
    var stack: [64]u32 = undefined;
    var top: usize = 0;
    var at: usize = 0;
    while (true) {
        const op = code[at];
        at += 1;
        switch (op) {
            .push => |n| {
                stack[top] = n;
                top += 1;
            },
            .get => |slot| {
                stack[top] = slots[slot];
                top += 1;
            },
            .set => |slot| {
                top -= 1;
                slots[slot] = stack[top];
            },
            .load => stack[top - 1] = memory[stack[top - 1]],
            .store => {
                top -= 2;
                memory[stack[top + 1]] = stack[top];
            },
            .jump => |to| {
                top -= 1;
                if (stack[top] != 0) at = to;
            },
            .halt => return slots[1],
            .add, .mul, .xor, .@"and", .shr, .rot => {
                top -= 1;
                const a = stack[top - 1];
                const b = stack[top];
                stack[top - 1] = switch (op) {
                    .add => a +% b,
                    .mul => a *% b,
                    .xor => a ^ b,
                    .@"and" => a & b,
                    .rot => std.math.rotl(u32, a, b),
                    else => a >> @intCast(b),
                };
            },
        }
    }
}

pub fn run(gpa: std.mem.Allocator, seed: u32, loops: u32) !u32 {
    const code = try assemble(gpa, program);
    defer gpa.free(code);
    return execute(code, .{ seed, 0, 0, loops });
}
