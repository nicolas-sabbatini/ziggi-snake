const std = @import("std");
const rl = @import("raylib");

var has_been_initialized: bool = false;
var render_texture: rl.RenderTexture2D = undefined;
var size: rl.Vector2 = undefined;

pub fn setup(virtual_size: rl.Vector2) !void {
    render_texture = try rl.loadRenderTexture(@intFromFloat(virtual_size.x), @intFromFloat(virtual_size.y));
    size = virtual_size;
    has_been_initialized = true;
}

pub fn free() void {
    if (!has_been_initialized) {
        return;
    }
    rl.unloadRenderTexture(render_texture);
    has_been_initialized = false;
}

pub fn set_filter(filter: rl.TextureFilter) void {
    rl.setTextureFilter(render_texture.texture, filter);
}

pub fn start_draw() void {
    rl.beginTextureMode(render_texture);
}

pub fn stop_draw() void {
    rl.endTextureMode();
}

pub fn calculate_scale(parent: rl.Vector2) f32 {
    return @min(parent.x / size.x, parent.y / size.y);
}

pub fn calculate_mouse_position() ?rl.Vector2 {
    const screen = rl.Vector2{ .x = @floatFromInt(rl.getScreenWidth()), .y = @floatFromInt(rl.getScreenHeight) };
    const mouse = rl.getMousePosition();
    const scale = calculate_scale(screen);
    const virtual_mouse = rl.Vector2{
        .x = (mouse.x - (screen.x - (size.x * scale)) * 0.5) / scale,
        .y = (mouse.y - (screen.y - (size.y * scale)) * 0.5) / scale,
    };
    if (virtual_mouse.x < 0.0 or virtual_mouse.x >= size.x or virtual_mouse.y < 0.0 or virtual_mouse.y >= size.y) {
        return null;
    }
    return virtual_mouse;
}

pub fn get_render_texture() *rl.Texture {
    return &render_texture.texture;
}

pub fn get_render_target() rl.Rectangle {
    return rl.Rectangle{
        .x = 0.0,
        .y = 0.0,
        .width = size.x,
        .height = -size.y,
    };
}

pub fn get_render_size(screen: rl.Vector2) rl.Rectangle {
    const scale = calculate_scale(screen);
    return rl.Rectangle{
        .x = (screen.x - size.x * scale) * 0.5,
        .y = (screen.y - size.y * scale) * 0.5,
        .width = size.x * scale,
        .height = size.y * scale,
    };
}

pub fn present() void {
    const screen = rl.Vector2{ .x = @floatFromInt(rl.getScreenWidth()), .y = @floatFromInt(rl.getScreenHeight()) };
    rl.beginDrawing();
    rl.clearBackground(.black);
    rl.drawTexturePro(
        render_texture.texture,
        get_render_target(),
        get_render_size(screen),
        rl.Vector2{ .x = 0.0, .y = 0.0 },
        0.0,
        .white,
    );
    rl.endDrawing();
}
