const std = @import("std");

pub fn build(b: *std.Build) !void {
    const id = "ff-author-id.ff-app-id";

    const exe = b.addExecutable(.{
        .name = id,
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = b.resolveTargetQuery(.{
                .cpu_arch = .wasm32,
                .os_tag = .freestanding,
            }),
            .optimize = .small,
        }),
    });

    exe.root_module.addImport("ff", b.dependency("ff", .{}).module("ff"));

    exe.entry = .disabled;
    exe.rdynamic = true;

    b.installArtifact(exe);

    // firefly_cli build installs the ROM into the VFS; the outer install step
    // is what lets zig build --watch track the source files for rebuilds.
    const build_cmd = b.addSystemCommand(&[_][]const u8{
        "firefly_cli",
        "build",
        "--no-tip",
    });
    build_cmd.step.dependOn(b.getInstallStep());

    // Launch reloads the app from VFS in an already running emulator, so the
    // emulator process itself is never blocked by --watch.
    const reload_cmd = b.addSystemCommand(&[_][]const u8{
        "sh",
        "-c",
        b.fmt("firefly_cli runtime launch {s} >/dev/null 2>&1 || (firefly_cli emulator --id {s} &)", .{ id, id }),
    });
    reload_cmd.step.dependOn(&build_cmd.step);

    const run_step = b.step("run", "Build, install, and reload app in the Firefly Zero emulator");
    run_step.dependOn(&reload_cmd.step);
}
