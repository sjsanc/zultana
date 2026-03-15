const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // ── Dependencies ──────────────────────────────────────────────
    // Add new deps here: b.dependency("name", .{ .target = target, .optimize = optimize })
    // Then wire them into exe.root_module via .imports or addImport()
    const toml_dep = b.dependency("toml", .{ .target = target, .optimize = optimize });

    // ── Library module (importable as "zultana") ──────────────────
    const mod = b.addModule("zultana", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
    });

    // ── Executable ────────────────────────────────────────────────
    const exe = b.addExecutable(.{
        .name = "zultana",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "zultana", .module = mod },
                .{ .name = "toml", .module = toml_dep.module("toml") },
            },
        }),
    });

    b.installArtifact(exe);

    // ── Run step (`zig build run -- args`) ────────────────────────
    const run_step = b.step("run", "Run the app");
    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);
    run_cmd.step.dependOn(b.getInstallStep());
    if (b.args) |args| {
        run_cmd.addArgs(args);
    }

    // ── Tests (`zig build test`) ──────────────────────────────────
    const mod_tests = b.addTest(.{ .root_module = mod });
    const exe_tests = b.addTest(.{ .root_module = exe.root_module });
    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&b.addRunArtifact(mod_tests).step);
    test_step.dependOn(&b.addRunArtifact(exe_tests).step);
}
