const sdl = @import("sdl3");
const std = @import("std");
const Pixels = @import("pixels").Pixels;

const fps = 10;
const screen_width = 800;
const screen_height = 800;

pub fn main() !void {
    defer sdl.shutdown();

    const init_flags = sdl.InitFlags{ .video = true };
    try sdl.init(init_flags);
    defer sdl.quit(init_flags);

    const window = try sdl.video.Window.init("Snake", screen_width, screen_height, .{});
    defer window.deinit();

    var fps_capper = sdl.extras.FramerateCapper(f32){ .mode = .{ .limited = fps } };

    var buffer = [_]u32{0} ** (screen_width * screen_height);
    var pixels = Pixels.init(&buffer, screen_width, screen_height);

    pixels.clearBuffer(0x000000FF);
    pixels.triangle(400, 200, 200, 600, 600, 600, 0x000000FF);
    //pixels.line(50, 700, 400, 80, 0xFF0000FF);

    var running = true;
    while (running) {
        const dt = fps_capper.delay();
        _ = dt;

        const surface = try window.getSurface();
        const array_surface = try sdl.surface.Surface.initFrom(
            screen_width, 
            screen_height, 
            .array_abgr_32, 
            @ptrCast(pixels.buffer)
        );
        defer array_surface.deinit();

        try array_surface.blit(null, surface, null);

        try window.updateSurface();

        while (sdl.events.poll()) |event| {
            switch (event) {
                .key_down => |key| {
                    switch (key.key.?) {
                        .escape => running = false,
                        else => {},
                    }
                },
                .quit => running = false,
                .terminating => running = false,
                else => {},
            }
        }
    }
}
