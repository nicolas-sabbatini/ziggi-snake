const std = @import("std");
const rl = @import("raylib");
const c = @import("globals.zig");
const dice_bag = @import("dice_bag.zig");

const Snake = struct {
    x: usize,
    y: usize,
    is_head: bool,
};

const Food = struct {
    x: usize,
    y: usize,
};

var arena: std.heap.ArenaAllocator = undefined;

var snake: std.ArrayList(Snake) = undefined;
var food: ?Food = null;
const move_timer_base = 0.250;
var move_timer = move_timer_base;

const x_cels: usize = c.SCREEN_WIDTH / c.TILE_SIZE;
const y_cels: usize = c.SCREEN_HEIGHT / c.TILE_SIZE;

pub fn init() void {
    arena = std.heap.ArenaAllocator.init(c.ALLOCATOR);
    snake = std.ArrayList(Snake).init(arena.allocator());
}

pub fn update() c.States {
    return c.States.GAME;
}

pub fn draw() void {
    rl.clearBackground(rl.Color.white);
    for (0..x_cels) |x| {
        for (0..y_cels) |y| {
            rl.drawRectangle(
                @intCast(x * c.TILE_SIZE + 2),
                @intCast(y * c.TILE_SIZE + 2),
                @intCast(c.TILE_SIZE - 4),
                @intCast(c.TILE_SIZE - 4),
                rl.Color.light_gray,
            );
        }
    }
}

pub fn free() void {
    snake.deinit();
    arena.deinit();
}
