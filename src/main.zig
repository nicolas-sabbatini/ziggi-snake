const std = @import("std");
const rl = @import("raylib");
const c = @import("globals.zig");
const letterbox = @import("letterbox.zig");
const dice_bag = @import("dice_bag.zig");

const game_state = @import("game_state.zig");

pub fn main() anyerror!void {
    // Initialization
    rl.setConfigFlags(rl.ConfigFlags{
        .window_resizable = true,
        .vsync_hint = true,
    });
    rl.initWindow(c.SCREEN_WIDTH, c.SCREEN_HEIGHT, c.TITLE);
    rl.setWindowMinSize(c.SCREEN_WIDTH, c.SCREEN_HEIGHT);
    rl.setTargetFPS(60);
    rl.setExitKey(rl.KeyboardKey.null);
    defer rl.closeWindow();

    try letterbox.setup(rl.Vector2{
        .x = @floatFromInt(c.SCREEN_WIDTH),
        .y = @floatFromInt(c.SCREEN_HEIGHT),
    });
    letterbox.set_filter(rl.TextureFilter.bilinear);
    defer letterbox.free();

    dice_bag.init(0);

    var state = c.States.EMPTY;
    var new_state = c.States.GAME;
    // Main loop
    while (!rl.windowShouldClose() and state != c.States.EXIT) {
        // Check state change
        if (state != new_state) {
            // Free old state
            switch (state) {
                .GAME => game_state.free(),
                else => {},
            }
            state = new_state;
            // Init new state
            switch (state) {
                .GAME => game_state.init(),
                .EXIT => break,
                else => {},
            }
        }

        // Update
        switch (state) {
            .GAME => {
                new_state = game_state.update();
            },
            else => {},
        }

        // Draw
        letterbox.start_draw();
        switch (state) {
            .GAME => game_state.draw(),
            else => {},
        }
        letterbox.stop_draw();

        letterbox.present();
    }
}
