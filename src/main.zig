const std = @import("std");
const rl = @import("raylib");
const g = @import("globals.zig");
const letterbox = @import("letterbox.zig");
const dice_bag = @import("dice_bag.zig");
const game_state = @import("game_state.zig");

var state = g.States.EMPTY;
var new_state = g.States.GAME;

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
    // Initialization dice bag
    dice_bag.init(0);
    // Main loop
    while (true) {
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
        // We have to close the app
        if (rl.windowShouldClose()) {
            new_state = .EXIT;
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

// Load all test
test {
    @import("std").testing.refAllDecls(@This());
}
