const std = @import("std");
const rl = @import("raylib");
const g = @import("../globals.zig");

// Simple memory managment
var allocator: std.heap.ArenaAllocator = undefined;
var arena: []?Node = undefined;

pub fn set_up(base_allocator: std.mem.Allocator, arena_max_size: usize) !void {
    allocator = std.heap.ArenaAllocator.init(base_allocator);
    arena = try allocator.allocator().alloc(?Node, arena_max_size);
    for (arena) |*entry| {
        entry.* = null;
    }
}

pub fn free() void {
    for (arena) |entry| {
        if (entry != null) {
            entry.children.deinit();
        }
    }
    allocator.allocator().free(arena);
    allocator.deinit();
}

pub fn get_node(id: usize) ?*Node {
    return arena[id];
}

fn alloc_ui(node: Node) *Node {
    for (arena, 0..) |*entry, i| {
        if (entry.* == null) {
            entry.* = node;
            entry.*.?.id = i;
            return &entry.*.?;
        }
    }
    @panic("Can't alloc a new ui node");
}

// Definiciones
pub const Edges = struct {
    left: f32,
    top: f32,
    right: f32,
    bottom: f32,
};

pub const LayoutDirection = enum {
    bottom_top,
    left_right,
    right_left,
    top_bottom,
};

pub const SizingTag = enum {
    fill_parent,
    fit_content,
    fixed,
    grow,
};

pub const SizingOption = union(SizingTag) {
    fill_parent: void,
    fit_content: void,
    fixed: f32,
    grow: struct { min: ?rl.Vector2, max: rl.Vector2 },
};

pub const Sizing = struct { width: SizingOption, height: SizingOption };

pub const NodeConstructor = struct {
    // Config variables
    child_gap: f32 = 0.0,
    layout: LayoutDirection = LayoutDirection.left_right,
    padding: Edges = Edges{ .left = 0.0, .top = 0.0, .right = 0.0, .bottom = 0.0 },
    sizing: Sizing = .{ .width = SizingOption.fit_content, .height = SizingOption.fit_content },
    // Box properties
    background_color: rl.Color = rl.Color.init(255, 255, 255, 0),
    line_color: rl.Color = rl.Color.init(255, 255, 255, 0),
    corner_radius: f32 = 0.0,
    // Text
    text: [:0]const u8 = &.{},
    text_color: rl.Color = rl.Color.black,
    // Reactivity
    update: ?*fn (*Node, is_hoverd: bool, mouse_position: rl.Vector2) void = null,
};

pub const Node = struct {
    id: usize,
    parent: ?usize = null,
    children: std.ArrayList(usize),
    // Config variables
    child_gap: f32 = 0.0,
    layout: LayoutDirection = LayoutDirection.left_right,
    padding: Edges = Edges{ .left = 0.0, .top = 0.0, .right = 0.0, .bottom = 0.0 },
    sizing: Sizing = .{ .width = SizingOption.fit_content, .height = SizingOption.fit_content },
    // Box properties
    background_color: rl.Color = rl.Color.init(255, 255, 255, 0),
    line_color: rl.Color = rl.Color.init(255, 255, 255, 0),
    corner_radius: f32 = 0.0,
    // Calculated variables
    position: rl.Vector2 = rl.Vector2.init(0.0, 0.0),
    size: rl.Vector2 = rl.Vector2.init(0.0, 0.0),
    // Text
    text: [:0]const u8 = &.{},
    text_color: rl.Color = rl.Color.black,
    // Reactivity
    update: ?*fn (*Node, is_hoverd: bool, mouse_position: rl.Vector2) void = null,

    fn add_children(self: *Node, children: *Node) !void {
        try self.children.append(children.id);
        children.parent = self.id;
    }
};

// Functions
pub fn new_node(constructor: NodeConstructor) *Node {
    return alloc_ui(.{
        .id = undefined,
        .background_color = constructor.background_color,
        .child_gap = constructor.child_gap,
        .corner_radius = constructor.corner_radius,
        .layout = constructor.layout,
        .line_color = constructor.line_color,
        .padding = constructor.padding,
        .sizing = constructor.sizing,
        .text = constructor.text,
        .text_color = constructor.text_color,
        .update = constructor.update,
        .children = std.ArrayList(usize).init(allocator.allocator()),
    });
}

pub fn draw(component: *const Node) void {
    const rec = rl.Rectangle.init(component.position.x, component.position.y, component.size.x, component.size.y);
    rl.drawRectangleRounded(rec, component.corner_radius, 100, component.background_color);
    rl.drawRectangleRoundedLines(rec, component.corner_radius, 100, component.line_color);
    for (component.children.items) |child| {
        draw(&arena[child].?);
    }
}

fn new_child_origin(ui: *const Node, origin: rl.Vector2) rl.Vector2 {
    return switch (ui.layout) {
        LayoutDirection.left_right => rl.Vector2.init(origin.x + ui.padding.left, origin.y + ui.padding.top),
        LayoutDirection.right_left => rl.Vector2.init(origin.x + ui.size.x - ui.padding.right, origin.y + ui.padding.top),
        LayoutDirection.top_bottom => rl.Vector2.init(origin.x + ui.padding.left, origin.y + ui.padding.top),
        LayoutDirection.bottom_top => rl.Vector2.init(origin.x + ui.padding.left, origin.y + ui.size.y - ui.padding.bottom),
    };
}

fn update_child_origin_offset(ui: *const Node, origin: *rl.Vector2, children: usize) void {
    switch (ui.layout) {
        LayoutDirection.left_right => {
            if (children > 0) {
                origin.x += arena[ui.children.items[children - 1]].?.size.x;
            }
        },
        LayoutDirection.right_left => origin.x -= arena[ui.children.items[children]].?.size.x,
        LayoutDirection.top_bottom => {
            if (children > 0) {
                origin.y += arena[ui.children.items[children - 1]].?.size.y;
            }
        },
        LayoutDirection.bottom_top => origin.y -= arena[ui.children.items[children]].?.size.y,
    }
}

fn update_child_origin_gap(ui: *const Node, origin: *rl.Vector2) void {
    switch (ui.layout) {
        LayoutDirection.left_right => origin.x += ui.child_gap,
        LayoutDirection.right_left => origin.x -= ui.child_gap,
        LayoutDirection.top_bottom => origin.y += ui.child_gap,
        LayoutDirection.bottom_top => origin.y -= ui.child_gap,
    }
}

fn calculate_position(component: *Node, origin: rl.Vector2) void {
    component.position = origin;
    var child_origin = new_child_origin(component, origin);
    for (component.children.items, 0..) |child, i| {
        update_child_origin_offset(component, &child_origin, i);
        calculate_position(&arena[child].?, child_origin);
        update_child_origin_gap(component, &child_origin);
    }
}

fn calculate_grow_size(component: *Node) void {
    calculate_grow_width();
}

fn calculate_fit_width(component: *Node) void {
    switch (component.sizing.width) {
        .fixed => |size| component.*.size.x = size,
        .fit_content => {
            component.*.size.x = component.padding.left + component.padding.right;
            if (component.layout == LayoutDirection.left_right or component.layout == LayoutDirection.right_left) {
                if (component.children.items.len > 0) {
                    component.*.size.x += component.child_gap * @as(f32, @floatFromInt(component.children.items.len - 1));
                }
                for (component.children.items) |child| {
                    component.*.size.x += arena[child].?.size.x;
                }
            } else {
                var max: f32 = 0.0;
                for (component.children.items) |child| {
                    max = @max(max, arena[child].?.size.x);
                }
                component.*.size.x += max;
            }
        },
        else => {},
    }
}

fn calculate_fit_height(component: *Node) void {
    switch (component.sizing.height) {
        .fixed => |size| component.*.size.y = size,
        .fit_content => {
            component.*.size.y = component.padding.top + component.padding.bottom;
            if (component.layout == LayoutDirection.top_bottom or component.layout == LayoutDirection.bottom_top) {
                if (component.children.items.len > 0) {
                    component.*.size.y += component.child_gap * @as(f32, @floatFromInt(component.children.items.len - 1));
                }
                for (component.children.items) |child| {
                    component.*.size.y += arena[child].?.size.y;
                }
            } else {
                var max: f32 = 0.0;
                for (component.children.items) |child| {
                    max = @max(max, arena[child].?.size.y);
                }
                component.*.size.y += max;
            }
        },
        else => {},
    }
}

fn calculate_fit_size(component: *Node) void {
    for (component.children.items) |child| {
        calculate_fit_size(&arena[child].?);
    }
    calculate_fit_width(component);
    calculate_fit_height(component);
}

var root: *Node = undefined;

pub fn gui_test_start() void {
    set_up(std.heap.page_allocator, 500) catch @panic("YOLO");
    root = new_node(.{
        .background_color = rl.Color.beige,
        .layout = LayoutDirection.right_left,
        .child_gap = 10.0,
        .padding = Edges{ .left = 10.0, .right = 10.0, .top = 10.0, .bottom = 10.0 },
    });

    root.add_children(new_node(.{
        .background_color = rl.Color.blue,
        .sizing = .{ .width = .{ .fixed = 100.0 }, .height = .{ .fixed = 100.0 } },
    })) catch @panic("YOLO 1");
    root.add_children(new_node(.{
        .background_color = rl.Color.dark_purple,
        .sizing = .{ .width = .{ .fixed = 50.0 }, .height = .{ .fixed = 150.0 } },
    })) catch @panic("YOLO 2");
    root.add_children(new_node(.{
        .background_color = rl.Color.red,
        .sizing = .{ .width = .{ .fixed = 50.0 }, .height = .{ .fixed = 50.0 } },
    })) catch @panic("YOLO 3");
}

pub fn gui_test() void {
    calculate_fit_size(root);
    calculate_position(root, rl.Vector2.init(0.0, 0.0));
    draw(root);
    rl.drawRectangleV(rl.Vector2.init(405.0, 0.0), rl.Vector2.init(100.0, 400.0), .black);
}
