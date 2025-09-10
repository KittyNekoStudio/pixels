const std = @import("std");

pub fn Pixels(comptime width: u32, comptime height: u32) type {
    return struct {
        buffer: [width * height]u32 = .{0} ** (width * height),
        width: u32 = width,
        height: u32 = height,

        const Self = @This();

        pub fn init() Self {
            return .{ .buffer = .{0} ** (width * height), .width = width, .height = height };
        }

        pub fn setPixel(self: *Self, x: u32, y: u32, color: u32) void {
            if (x < self.width and y < self.width) {
                self.buffer[self.width * y + x] = color;
            }
        }

        pub fn clearBuffer(self: *Self, clear_color: u32) void {
            for (&self.buffer) |*pixel| {
                pixel.* = clear_color;
            }
        }

        pub fn clearRange(self: *Self, clear_color: u32, x_start: u32, x_end: u32, y_start: u32, y_end: u32) void {
            std.debug.assert(y_end * self.height <= self.buffer.len);

            for (y_start..y_end) |col| {
                const col_size = col * self.width;
                for (x_start..x_end) |row| {
                    self.buffer[col_size + row] = clear_color;
                }
            }
        }

        pub fn rectangle(self: *Self, x: u32, y: u32, rwidth: usize, rheight: usize, color: u32) void {
            std.debug.assert(y + rheight <= self.height);
            std.debug.assert(x + rwidth <= self.width);

            var row = y;
            for (0..rheight) |_| {
                defer row += 1;

                const row_size = row * self.width;
                for (0..rwidth) |offset| {
                    self.buffer[row_size + x + offset] = color;
                }
            }
        }

        pub fn line(self: *Self, x1: u32, y1: u32, x2: u32, y2: u32, color: u32) void {
            var ix1: i32 = @intCast(x1);
            var ix2: i32 = @intCast(x2);
            var iy1: i32 = @intCast(y1);
            var iy2: i32 = @intCast(y2);

            const dx = ix2 - ix1;
            const dy = iy2 - iy1;

            if (dx == 0 and dy == 0) {
                self.setPixel(x1, y1, color);
                return;
            }

            if (@abs(dx) > @abs(dy)) {
                if (ix1 > ix2) {
                    std.mem.swap(i32, &ix1, &ix2);
                    std.mem.swap(i32, &iy1, &iy2);
                }

                var x = ix1;
                while (x <= ix2) : (x += 1) {
                    const y = @divTrunc(dy * (x - ix1), dx) + iy1;
                    self.setPixel(@intCast(x), @intCast(y), color);
                }
            } else {
                if (iy1 > iy2) {
                    std.mem.swap(i32, &ix1, &ix2);
                    std.mem.swap(i32, &iy1, &iy2);
                }

                var y = iy1;
                while (y <= iy2) : (y += 1) {
                    const x = @divTrunc(dx * (y - iy1), dy) + ix1;
                    self.setPixel(@intCast(x), @intCast(y), color);
                }
            }
        }

        pub fn triangle(
            self: *Self, 
            x1: u32, 
            y1: u32, 
            x2: u32, 
            y2: u32, 
            x3: u32, 
            y3: u32, 
            _: u32
        ) void {
            self.line(x1, y1, x2, y2, 0xFF0000FF);
            self.line(x2, y2, x3, y3, 0x00FF00FF);
            self.line(x3, y3, x1, y1, 0x0000FFFF);
        }
    };
}
