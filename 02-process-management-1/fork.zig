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
        std.debug.print("[Child] PID: {}, PPID: {}\n", .{ linux.getpid(), linux.getppid() });
        linux.exit(0);
    } else {
        // Parent process
        std.debug.print("[Parent] PID: {}, Child PID: {}\n", .{ linux.getpid(), fork_result });

        var status: i32 = 0;
        const child_pid: linux.pid_t = @intCast(fork_result);
        const wait_result = linux.waitpid(child_pid, &status, 0);
        const wait_errno = linux.errno(wait_result);
        if (wait_errno != .SUCCESS) {
            std.debug.print("Waitpid failed: {s}\n", .{@tagName(wait_errno)});
            return error.WaitpidFailed;
        }
    }
}
