const std = @import("std");
const rl = @import("raylib");
const g = @import("globals.zig");
const letterbox = @import("letterbox.zig");

const gui = @import("gui/root.zig");

pub fn main() anyerror!void {
    // Initialization RL
    rl.setConfigFlags(rl.ConfigFlags{
        .window_resizable = true,
        .vsync_hint = true,
    });
    rl.initWindow(g.SCREEN_WIDTH, g.SCREEN_HEIGHT, g.TITLE);
    rl.setWindowMinSize(g.SCREEN_WIDTH, g.SCREEN_HEIGHT);
    rl.setTargetFPS(60);
    rl.setExitKey(rl.KeyboardKey.null);
    defer rl.closeWindow();
    // Initialization letterbox
    try letterbox.setup(rl.Vector2{
        .x = @floatFromInt(g.SCREEN_WIDTH),
        .y = @floatFromInt(g.SCREEN_HEIGHT),
    }, g.ALLOCATOR);
    letterbox.set_texture_filter(rl.TextureFilter.bilinear);
    defer letterbox.free();
    // Start test
    gui.gui_test_start();
    // Main loop
    while (!rl.windowShouldClose()) {
        letterbox.start_draw();
        rl.clearBackground(rl.Color.white);
        gui.gui_test();
        letterbox.stop_draw();
        letterbox.present();
    }
}
