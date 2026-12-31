const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const pcre2 = b.addTranslateC(.{ .root_source_file = b.path("src/pcre2.h"), .target = target, .optimize = optimize });
    pcre2.linkSystemLibrary("pcre2-8", .{});
    const root = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
        .imports = &.{.{ .name = "pcre2", .module = pcre2.createModule() }},
    });
    b.installArtifact(b.addExecutable(.{ .name = "arena", .root_module = root }));
    const tests = b.addRunArtifact(b.addTest(.{ .root_module = root }));
    b.step("test", "Run the unit tests").dependOn(&tests.step);
}
