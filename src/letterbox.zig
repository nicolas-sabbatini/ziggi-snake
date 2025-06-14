const std = @import("std");
const rl = @import("raylib");

pub const Errors = error{
    OutOfCapacity,
    NoInitialization,
};

pub const Rig = struct {
    render_texture: rl.RenderTexture2D,
    size: rl.Vector2,
    name: []const u8,

    fn free(self: *Rig) void {
        rl.unloadRenderTexture(self.render_texture);
    }

    pub fn set_filter(self: *Rig, filter: rl.TextureFilter) void {
        rl.setTextureFilter(self.render_texture.texture, filter);
    }

    pub fn start_draw(self: *Rig) void {
        rl.beginTextureMode(self.render_texture);
    }

    pub fn stop_draw(_: *Rig) void {
        rl.endTextureMode();
    }

    pub fn calculate_scale(self: *Rig, parent: rl.Vector2) f32 {
        return @min(parent.x / self.size.x, parent.y / self.size.y);
    }

    pub fn calculate_mouse_position(self: *Rig, parent: rl.Vector2, mouse: rl.Vector2) ?rl.Vector2 {
        const scale = self.calculate_scale(parent);
        const virtual_mouse = rl.Vector2{
            .x = (mouse.x - (parent.x - (self.size.x * scale)) * 0.5) / scale,
            .y = (mouse.y - (parent.y - (self.size.y * scale)) * 0.5) / scale,
        };
        if (virtual_mouse.x < 0.0 or virtual_mouse.x >= self.size.x or virtual_mouse.y < 0.0 or virtual_mouse.y >= self.size.y) {
            return null;
        }
        return virtual_mouse;
    }

    pub fn get_render_texture(self: *Rig) *rl.Texture {
        return &self.render_texture.texture;
    }

    pub fn get_render_target(self: *Rig) rl.Rectangle {
        return rl.Rectangle{
            .x = 0.0,
            .y = 0.0,
            .width = self.size.x,
            .height = -self.size.y,
        };
    }

    pub fn get_render_size(self: *Rig, parent: rl.Vector2) rl.Rectangle {
        const scale = self.calculate_scale(parent);
        return rl.Rectangle{
            .x = (parent.x - self.size.x * scale) * 0.5,
            .y = (parent.y - self.size.y * scale) * 0.5,
            .width = self.size.x * scale,
            .height = self.size.y * scale,
        };
    }
};

const MemoryType = union(enum) {
    empty,
    rig: Rig,
};

var arena: std.heap.ArenaAllocator = undefined;
var memory: []MemoryType = undefined;
var has_been_initialized: bool = false;

pub fn setup(allocator: std.mem.Allocator, size: usize) !void {
    arena = std.heap.ArenaAllocator.init(allocator);
    memory = try arena.allocator().alloc(MemoryType, size);
    for (memory) |*slot| {
        slot.* = .empty;
    }
    has_been_initialized = true;
}

pub fn free() void {
    if (!has_been_initialized) {
        return;
    }
    // Si no le digo que utilize object como puntero, sino no puedo mutar la variable
    for (memory) |*object| {
        // Destructuro object
        switch (object.*) {
            .empty => {},
            // Y utilizo rig como puntero, para destructurarlo y mutarlo
            .rig => |*rig| {
                rig.*.free();
                object.* = .empty;
            },
        }
    }
    arena.allocator().free(memory);
    arena.deinit();
    has_been_initialized = false;
}

pub fn new_rig(size: rl.Vector2, name: []const u8) !*Rig {
    if (!has_been_initialized) {
        return Errors.NoInitialization;
    }
    // Obtenemos el primer lugar vacío
    var i: usize = 0;
    while (i < memory.len) {
        switch (memory[i]) {
            .empty => break,
            .rig => i += 1,
        }
    }
    // Si no tenemos ninguno error, no podemos realocar ya que perderíamos todos los punteros
    if (i >= memory.len) {
        return Errors.OutOfCapacity;
    }
    // Insertamos
    memory[i] = MemoryType{ .rig = Rig{
        .render_texture = try rl.loadRenderTexture(@intFromFloat(size.x), @intFromFloat(size.y)),
        .size = size,
        .name = name,
    } };
    // Retornamos puntero
    return &memory[i].rig;
}

fn delete_rig_by_name(name: []const u8) !void {
    if (!has_been_initialized) {
        return Errors.NoInitialization;
    }
    for (memory) |*object| {
        switch (object.*) {
            .empty => {},
            .rig => |*rig| {
                if (std.mem.eql(u8, rig.name, name)) {
                    rig.*.free();
                    object.* = .empty;
                    break;
                }
            },
        }
    }
}
