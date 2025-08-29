const std = @import("std");
const rlz = @import("raylib_zig");

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const raylib_dep = b.dependency("raylib_zig", .{
        .target = target,
        .optimize = optimize,
        .shared = target.query.os_tag != .emscripten,
    });

    const raylib = raylib_dep.module("raylib");
    const raygui = raylib_dep.module("raygui");
    const raylib_artifact = raylib_dep.artifact("raylib");

    //web exports are completely separate
    if (target.query.os_tag == .emscripten) {
        // Build wasm
        const exe_lib = try rlz.emcc.compileForEmscripten(b, "ziggi-snake", "src/main.zig", target, optimize);
        exe_lib.linkLibrary(raylib_artifact);
        exe_lib.root_module.addImport("raylib", raylib);
        exe_lib.root_module.addImport("raygui", raygui);

        // Note that raylib itself is not actually added to the exe_lib output file, so it also needs to be linked with emscripten.
        const link_step = try rlz.emcc.linkWithEmscripten(b, &[_]*std.Build.Step.Compile{ exe_lib, raylib_artifact });

        // This lets your program access files like "resources/my-image.png":
        // link_step.addArg("--embed-file");
        // link_step.addArg("assets/");

        // Custom html
        link_step.addArg("--shell-file");
        link_step.addArg("shell.html");

        b.getInstallStep().dependOn(&link_step.step);
        const run_step = try rlz.emcc.emscriptenRunStep(b);
        run_step.step.dependOn(&link_step.step);
        const run_option = b.step("run", "Run ziggi-snake");
        run_option.dependOn(&run_step.step);
    } else {
        // Build module
        const exe_mod = b.createModule(.{
            .root_source_file = b.path("src/main_2.zig"),
            .target = target,
            .optimize = optimize,
        });
        exe_mod.addImport("raylib", raylib);
        exe_mod.addImport("raygui", raygui);
        exe_mod.linkLibrary(raylib_artifact);

        // Build exe
        const exe = b.addExecutable(.{
            .name = "ziggi-snake",
            .root_module = exe_mod,
        });

        b.installArtifact(exe);
        const run_cmd = b.addRunArtifact(exe);
        run_cmd.step.dependOn(b.getInstallStep());
        const run_step = b.step("run", "Run the app");
        run_step.dependOn(&run_cmd.step);

        // Test
        const exe_unit_tests = b.addTest(.{
            .root_module = exe_mod,
        });
        const run_exe_unit_tests = b.addRunArtifact(exe_unit_tests);
        const test_step = b.step("test", "Run unit tests");
        test_step.dependOn(&run_exe_unit_tests.step);
    }
}
