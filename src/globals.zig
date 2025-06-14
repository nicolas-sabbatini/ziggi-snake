const std = @import("std");
const builtin = @import("builtin");

pub const ALLOCATOR = if (builtin.target.cpu.arch.isWasm()) std.heap.c_allocator else std.heap.page_allocator;

pub const SCREEN_WIDTH = 800;
pub const SCREEN_HEIGHT = 600;

pub const VERSION = "0.0.1";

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
