const std = @import("std");
const builtin = @import("builtin");

pub const ALLOCATOR: std.mem.Allocator = if (builtin.target.cpu.arch.isWasm()) std.heap.c_allocator else std.heap.page_allocator;

pub const SCREEN_WIDTH: usize = 800;
pub const SCREEN_HEIGHT: usize = 608;

pub const TILE_SIZE: usize = 32;

pub const VERSION: *const [5:0]u8 = "0.0.1";
pub const TITLE: *const [11:0]u8 = "Ziggi Snake";

pub const States = enum {
    EMPTY,
    EXIT,
    GAME,
};

test "Usless test" {
    std.debug.print("Usless test\n", .{});
    try std.testing.expect(SCREEN_WIDTH == 800);
    try std.testing.expect(SCREEN_HEIGHT == 600);
    std.debug.print("Usless test is OK\n", .{});
}
