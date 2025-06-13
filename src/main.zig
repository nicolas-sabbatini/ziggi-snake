const std = @import("std");
const rl = @import("raylib");
const c = @import("globals.zig");
const letterbox = @import("letterbox.zig");

pub fn main() anyerror!void {
    // Initialization
    //--------------------------------------------------------------------------------------
    rl.setConfigFlags(rl.ConfigFlags{
        .window_resizable = true,
        .vsync_hint = true,
    });
    rl.initWindow(c.SCREEN_WIDTH, c.SCREEN_HEIGHT, "Ziggi Snake");
    rl.setWindowMinSize(c.SCREEN_WIDTH, c.SCREEN_HEIGHT);
    rl.setTargetFPS(60);
    defer rl.closeWindow();

    try letterbox.setup(c.ALLOCATOR, 10);
    defer letterbox.free();

    var texture = try letterbox.new_rig(rl.Vector2{ .x = 800.0, .y = 600.0 }, "main");
    texture.set_filter(rl.TextureFilter.bilinear);
    //--------------------------------------------------------------------------------------
    while (!rl.windowShouldClose()) {
        // Update
        //----------------------------------------------------------------------------------
        const mouse = rl.getMousePosition();
        const screen = rl.Vector2{ .x = @floatFromInt(rl.getScreenWidth()), .y = @floatFromInt(rl.getScreenHeight()) };
        _ = texture.calculate_mouse_position(screen, mouse);
        const scale = texture.calculate_scale(screen);
        //----------------------------------------------------------------------------------

        // Draw
        //----------------------------------------------------------------------------------
        texture.start_draw();
        rl.clearBackground(.black);
        texture.stop_draw();

        rl.beginDrawing();
        rl.clearBackground(.white);
        rl.drawTexturePro(
            texture.get_render_texture(),
            texture.get_render_target(),
            rl.Rectangle{
                .x = (screen.x - texture.size.x * scale) * 0.5,
                .y = (screen.y - texture.size.y * scale) * 0.5,
                .width = texture.size.x * scale,
                .height = texture.size.y * scale,
            },
            rl.Vector2{ .x = 0.0, .y = 0.0 },
            0.0,
            .white,
        );
        rl.endDrawing();
        //----------------------------------------------------------------------------------
    }
}
