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
    rl.initWindow(c.SCREEN_WIDTH, c.SCREEN_HEIGHT, "Ziggi Snake");
    rl.setWindowMinSize(c.SCREEN_WIDTH, c.SCREEN_HEIGHT);
    rl.setTargetFPS(60);
    rl.setExitKey(rl.KeyboardKey.null);
    defer rl.closeWindow();

    try letterbox.setup(rl.Vector2{ .x = 800.0, .y = 600.0 });
    letterbox.set_filter(rl.TextureFilter.bilinear);
    defer letterbox.free();

    dice_bag.init(0);

    var state = c.States.EMPTY;
    var new_state = c.States.GAME;
    // Main loop
    while (!rl.windowShouldClose() and state != c.States.EXIT) {
        // Check state change
        if (state != new_state) {
            switch (state) {
                .GAME => game_state.free(),
                else => {},
            }
            state = new_state;
            switch (state) {
                .GAME => game_state.init(),
                else => {},
            }
        }

        // Update
        const screen = rl.Vector2{ .x = @floatFromInt(rl.getScreenWidth()), .y = @floatFromInt(rl.getScreenHeight()) };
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

        rl.beginDrawing();
        rl.clearBackground(.black);
        rl.drawTexturePro(
            letterbox.get_render_texture().*,
            letterbox.get_render_target(),
            letterbox.get_render_size(screen),
            rl.Vector2{ .x = 0.0, .y = 0.0 },
            0.0,
            .white,
        );
        rl.endDrawing();
    }
}
