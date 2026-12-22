const std = @import("std");
const posix = std.posix;

pub fn main() !void {
    const act: posix.Sigaction = .{
        .handler = .{ .handler = posix.SIG.IGN },
        .mask = posix.sigemptyset(),
        .flags = 0,
    };

    posix.sigaction(.INT, &act, null);

    while (true) {
        _ = std.os.linux.pause();
    }
}
