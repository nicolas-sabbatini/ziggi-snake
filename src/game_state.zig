const std = @import("std");
const rl = @import("raylib");
const c = @import("globals.zig");
const dice_bag = @import("dice_bag.zig");

const Position = struct {
    x: isize,
    y: isize,
};

const Looking = enum {
    LEFT,
    RIGHT,
    UP,
    DOWN,
};

const Command = struct {
    new_direction: Looking,
    time: f32 = 0.0,
};

var arena: std.heap.ArenaAllocator = undefined;

var snake: std.ArrayList(Position) = undefined;
var food: ?Position = null;
const move_timer_limit: f32 = 0.350;
var move_timer: f32 = 0.0;
var looking: Looking = Looking.UP;
var command_limit: f32 = move_timer_limit * 1.75;
var command_list: std.ArrayList(Command) = undefined;

const x_cels: isize = @intCast(c.SCREEN_WIDTH / c.TILE_SIZE);
const y_cels: isize = @intCast(c.SCREEN_HEIGHT / c.TILE_SIZE);

pub fn init() void {
    arena = std.heap.ArenaAllocator.init(c.ALLOCATOR);
    snake = std.ArrayList(Position).init(arena.allocator());
    for (0..3) |off_set| {
        snake.append(Position{
            .x = x_cels / 2,
            .y = y_cels / 2 + @as(isize, @intCast(off_set)),
        }) catch unreachable;
    }
    command_list = std.ArrayList(Command).init(arena.allocator());
}

fn select_direction() void {
    while (command_list.items.len > 0) {
        const head = command_list.orderedRemove(0);
        if (head.time <= command_limit and
            head.new_direction != looking and
            !(head.new_direction == Looking.DOWN and looking == Looking.UP) and
            !(head.new_direction == Looking.UP and looking == Looking.DOWN) and
            !(head.new_direction == Looking.LEFT and looking == Looking.RIGHT) and
            !(head.new_direction == Looking.RIGHT and looking == Looking.LEFT))
        {
            looking = head.new_direction;
            break;
        }
    }
}

fn move() void {
    var i = snake.items.len - 1;
    while (i > 0) : (i -= 1) {
        snake.items[i] = snake.items[i - 1];
    }
    switch (looking) {
        .UP => snake.items[0].y -= 1,
        .DOWN => snake.items[0].y += 1,
        .RIGHT => snake.items[0].x += 1,
        .LEFT => snake.items[0].x -= 1,
    }
}

pub fn update() c.States {
    const dt = rl.getFrameTime();
    move_timer += dt;
    for (command_list.items) |*co| {
        co.*.time += dt;
    }

    const last = command_list.getLastOrNull();
    if ((rl.isKeyDown(rl.KeyboardKey.up) or rl.isKeyDown(rl.KeyboardKey.w)) and (last == null or last.?.new_direction != Looking.UP)) {
        command_list.append(Command{ .new_direction = Looking.UP }) catch unreachable;
    }
    if ((rl.isKeyDown(rl.KeyboardKey.down) or rl.isKeyDown(rl.KeyboardKey.s)) and (last == null or last.?.new_direction != Looking.DOWN)) {
        command_list.append(Command{ .new_direction = Looking.DOWN }) catch unreachable;
    }
    if ((rl.isKeyDown(rl.KeyboardKey.left) or rl.isKeyDown(rl.KeyboardKey.a)) and (last == null or last.?.new_direction != Looking.LEFT)) {
        command_list.append(Command{ .new_direction = Looking.LEFT }) catch unreachable;
    }
    if ((rl.isKeyDown(rl.KeyboardKey.right) or rl.isKeyDown(rl.KeyboardKey.d)) and (last == null or last.?.new_direction != Looking.RIGHT)) {
        command_list.append(Command{ .new_direction = Looking.RIGHT }) catch unreachable;
    }

    if (food == null) {
        var x: isize = undefined;
        var y: isize = undefined;
        var can_spawn = false;
        reroll: while (!can_spawn) {
            x = dice_bag.unknown_dice(0, x_cels - 1, 0, 1);
            y = dice_bag.unknown_dice(0, y_cels - 1, 0, 1);
            for (snake.items) |body| {
                if (body.x == x and body.y == y) {
                    continue :reroll;
                }
            }
            can_spawn = true;
        }
        food = Position{
            .x = x,
            .y = y,
        };
    }

    if (move_timer >= move_timer_limit) {
        select_direction();
        move();
        move_timer = 0.0;
    }

    if (food.?.x == snake.items[0].x and food.?.y == snake.items[0].y) {
        food = null;
        snake.append(snake.getLast()) catch unreachable;
    }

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
    if (food != null) {
        rl.drawRectangle(
            @intCast(food.?.x * c.TILE_SIZE),
            @intCast(food.?.y * c.TILE_SIZE),
            @intCast(c.TILE_SIZE),
            @intCast(c.TILE_SIZE),
            rl.Color.red,
        );
    }
    for (0..snake.items.len) |i| {
        if (i == 0) {
            rl.drawRectangle(
                @intCast(snake.items[i].x * c.TILE_SIZE),
                @intCast(snake.items[i].y * c.TILE_SIZE),
                @intCast(c.TILE_SIZE),
                @intCast(c.TILE_SIZE),
                rl.Color.green,
            );
        } else {
            rl.drawRectangle(
                @intCast(snake.items[i].x * c.TILE_SIZE + 2),
                @intCast(snake.items[i].y * c.TILE_SIZE + 2),
                @intCast(c.TILE_SIZE - 4),
                @intCast(c.TILE_SIZE - 4),
                rl.Color.green,
            );
        }
    }
}

pub fn free() void {
    snake.deinit();
    command_list.deinit();
    arena.deinit();
}
