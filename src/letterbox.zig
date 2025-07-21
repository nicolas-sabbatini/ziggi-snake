const std = @import("std");
const rl = @import("raylib");

var has_been_initialized: bool = false;
var front_texture: rl.RenderTexture2D = undefined;
var back_texture: rl.RenderTexture2D = undefined;
var size: rl.Vector2 = undefined;
var shaders: std.ArrayList(rl.Shader) = undefined;
var clear_color = rl.Color.black;

pub fn setup(virtual_size: rl.Vector2, allocator: std.mem.Allocator) !void {
    if (has_been_initialized) {
        @panic("Letterbox has been initialized previously");
    }
    // Create textures
    front_texture = try rl.loadRenderTexture(@intFromFloat(virtual_size.x), @intFromFloat(virtual_size.y));
    back_texture = try rl.loadRenderTexture(@intFromFloat(virtual_size.x), @intFromFloat(virtual_size.y));
    // Allocate Shaders
    shaders = std.ArrayList(rl.Shader).init(allocator);
    // Set variables
    size = virtual_size;
    has_been_initialized = true;
}

pub fn free() void {
    if (!has_been_initialized) {
        @panic("Letterbox has not been initialized");
    }
    // Unload textures
    rl.unloadRenderTexture(front_texture);
    front_texture = undefined;
    rl.unloadRenderTexture(back_texture);
    back_texture = undefined;
    // Deallocate Shaders
    for (shaders.items) |s| {
        rl.unloadShader(s);
    }
    shaders.deinit();
    shaders = undefined;
    // Unload variables
    size = undefined;
    has_been_initialized = false;
    clear_color = rl.Color.black;
}

pub fn set_texture_filter(filter: rl.TextureFilter) void {
    if (!has_been_initialized) {
        @panic("Letterbox has not been initialized");
    }
    rl.setTextureFilter(front_texture.texture, filter);
}

pub fn set_clear_color(color: rl.Color) void {
    clear_color = color;
}

pub fn load_postprocessing(vsFileName: ?[:0]const u8, fsFileName: ?[:0]const u8) !void {
    const new_shader = try rl.loadShader(vsFileName, fsFileName);
    try shaders.append(new_shader);
}

pub fn start_draw() void {
    if (!has_been_initialized) {
        @panic("Letterbox has not been initialized");
    }
    rl.beginTextureMode(front_texture);
}

pub fn stop_draw() void {
    if (!has_been_initialized) {
        @panic("Letterbox has not been initialized");
    }
    rl.endTextureMode();
}

pub fn calculate_scale() f32 {
    if (!has_been_initialized) {
        @panic("Letterbox has not been initialized");
    }
    const x: f32 = @floatFromInt(rl.getScreenWidth());
    const y: f32 = @floatFromInt(rl.getScreenHeight());
    return @min(x / size.x, y / size.y);
}

pub fn calculate_margin() rl.Vector2 {
    if (!has_been_initialized) {
        @panic("Letterbox has not been initialized");
    }
    const scale = calculate_scale();
    const x: f32 = @floatFromInt(rl.getScreenWidth());
    const y: f32 = @floatFromInt(rl.getScreenHeight());
    return rl.Vector2{
        .x = (x - size.x * scale) * 0.5,
        .y = (y - size.y * scale) * 0.5,
    };
}

pub fn calculate_mouse_position() ?rl.Vector2 {
    if (!has_been_initialized) {
        @panic("Letterbox has not been initialized");
    }
    const mouse = rl.getMousePosition();
    const scale = calculate_scale();
    const margin = calculate_margin();
    const virtual_mouse = rl.Vector2{
        .x = (mouse.x - margin.x) / scale,
        .y = (mouse.y - margin.y) / scale,
    };
    if (virtual_mouse.x < 0.0 or virtual_mouse.x >= size.x or virtual_mouse.y < 0.0 or virtual_mouse.y >= size.y) {
        return null;
    }
    return virtual_mouse;
}

pub fn get_render_texture() *rl.Texture {
    if (!has_been_initialized) {
        @panic("Letterbox has not been initialized");
    }
    return &front_texture.texture;
}

pub fn get_render_rectangle() rl.Rectangle {
    if (!has_been_initialized) {
        @panic("Letterbox has not been initialized");
    }
    return rl.Rectangle{
        .x = 0.0,
        .y = 0.0,
        .width = size.x,
        .height = -size.y,
    };
}

pub fn get_render_size() rl.Rectangle {
    if (!has_been_initialized) {
        @panic("Letterbox has not been initialized");
    }
    const scale = calculate_scale();
    const margin = calculate_margin();
    return rl.Rectangle{
        .x = margin.x,
        .y = margin.y,
        .width = size.x * scale,
        .height = size.y * scale,
    };
}

pub fn present() void {
    if (!has_been_initialized) {
        @panic("Letterbox has not been initialized");
    }
    for (shaders.items) |s| {
        rl.beginTextureMode(back_texture);
        rl.beginShaderMode(s);
        rl.drawTexture(get_render_texture().*, 0, 0, rl.Color.white);
        rl.endShaderMode();
        rl.endTextureMode();
        const swap = back_texture;
        back_texture = front_texture;
        front_texture = swap;
    }
    rl.beginDrawing();
    rl.clearBackground(clear_color);
    rl.drawTexturePro(
        get_render_texture().*,
        get_render_rectangle(),
        get_render_size(),
        rl.Vector2{ .x = 0.0, .y = 0.0 },
        0.0,
        rl.Color.white,
    );
    rl.endDrawing();
}
