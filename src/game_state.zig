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

var has_been_initialized: bool = false;
var memory: []Snake = undefined;

pub fn init() void {
    has_been_initialized = true;
}

pub fn update() c.States {
    std.debug.print("New number! {d}\n", .{dice_bag.d20(0, 1)});
    return c.States.GAME;
}

pub fn draw() void {
    rl.clearBackground(.white);
}

pub fn free() void {
    has_been_initialized = true;
}
