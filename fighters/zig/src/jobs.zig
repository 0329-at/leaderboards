const std = @import("std");

pub const Job = enum { base64, bigint, csv, dates, digest, files, json, life, lru, markdown, matrix, mix, nbody, parse, regex, route, shapes, sieve, snapshots, sort, squeeze, trees, vm, words };

pub fn run(gpa: std.mem.Allocator, io: std.Io, job: Job, n: [3]u32) !u32 {
    return switch (job) {
        .base64 => @import("jobs/base64.zig").run(gpa, n[0], n[1]),
        .bigint => @import("jobs/bigint.zig").run(gpa, n[0], n[1], n[2]),
        .csv => @import("jobs/csv.zig").run(gpa, n[0], n[1]),
        .dates => @import("jobs/dates.zig").run(n[0], n[1]),
        .digest => @import("jobs/digest.zig").run(gpa, n[0], n[1], n[2]),
        .files => @import("jobs/files.zig").run(gpa, io, n[0], n[1]),
        .json => @import("jobs/json.zig").run(gpa, n[0], n[1]),
        .life => @import("jobs/life.zig").run(gpa, n[0], n[1], n[2]),
        .lru => @import("jobs/lru.zig").run(gpa, n[0], n[1], n[2]),
        .markdown => @import("jobs/markdown.zig").run(gpa, n[0], n[1]),
        .matrix => @import("jobs/matrix.zig").run(gpa, n[0], n[1]),
        .mix => @import("jobs/mix.zig").run(n[0], n[1]),
        .nbody => @import("jobs/nbody.zig").run(n[0], n[1]),
        .parse => @import("jobs/parse.zig").run(gpa, n[0], n[1], n[2]),
        .regex => @import("jobs/regex.zig").run(gpa, n[0], n[1]),
        .route => @import("jobs/route.zig").run(gpa, n[0], n[1]),
        .shapes => @import("jobs/shapes.zig").run(gpa, n[0], n[1]),
        .sieve => @import("jobs/sieve.zig").run(gpa, n[0], n[1]),
        .snapshots => @import("jobs/snapshots.zig").run(gpa, n[0], n[1]),
        .sort => @import("jobs/sort.zig").run(gpa, n[0], n[1]),
        .squeeze => @import("jobs/squeeze.zig").run(gpa, n[0], n[1]),
        .trees => @import("jobs/trees.zig").run(gpa, n[0], n[1], n[2]),
        .vm => @import("jobs/vm.zig").run(gpa, n[0], n[1]),
        .words => @import("jobs/words.zig").run(gpa, n[0], n[1]),
    };
}
