const std = @import("std");
const linux = std.os.linux;

pub fn main() !void {
    const fork_result = linux.fork();
    const fork_errno = linux.errno(fork_result);
    if (fork_errno != .SUCCESS) {
        std.debug.print("Fork failed: {s}\n", .{@tagName(fork_errno)});
        return error.ForkFailed;
    }

    if (fork_result == 0) {
        // Child process
        const pid = linux.getpid();
        std.debug.print(
            "[Child] PID: {}, PPID: {}\n",
            .{ pid, linux.getppid() },
        );

        var buf: [128]u8 = undefined;
        const msg = try std.mem.printSentinel(
            &buf,
            "pid={}からこんにちわ",
            .{pid},
            0,
        );

        const argv = [_:null]?[*:0]const u8{
            "echo",
            msg.ptr,
        };
        const envp = [_:null]?[*:0]const u8{};

        const result = linux.execve("/bin/echo", &argv, &envp);

        std.debug.print("Exec failed: {s}\n", .{
            @tagName(linux.errno(result)),
        });
        linux.exit(127);
    }

    // Parent process
    const child_pid: linux.pid_t = @intCast(fork_result);

    std.debug.print("[Parent] PID: {}, Child PID: {}\n", .{
        linux.getpid(),
        child_pid,
    });

    var status: i32 = 0;
    while (true) {
        switch (linux.errno(linux.waitpid(child_pid, &status, 0))) {
            .SUCCESS => break,
            .INTR => continue,
            else => return error.WaitFailed,
        }
    }
}
