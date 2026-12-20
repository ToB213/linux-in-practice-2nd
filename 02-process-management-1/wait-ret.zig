const std = @import("std");
const linux = std.os.linux;

pub fn main() !void {
    const result = linux.fork();
    if (linux.errno(result) != .SUCCESS) {
        return error.ForkFailed;
    }

    if (result == 0) {
        const argv = [_:null]?[*:0]const u8{"false"};
        const envp = [_:null]?[*:0]const u8{};
        const err = linux.execve("/bin/false", &argv, &envp);

        std.debug.print("execve failed: {s}", .{@tagName(linux.errno(err))});
        linux.exit(127);
    }

    const child_pid: linux.pid_t = @intCast(result);

    var status: i32 = 0;
    while (true) {
        const ret = linux.waitpid(child_pid, &status, 0);
        switch (linux.errno(ret)) {
            .SUCCESS => break,
            .INTR => continue,
            else => return error.WaitFailed,
        }
    }

    const s: u32 = @bitCast(status);
    if (linux.W.IFEXITED(s)) {
        const code = linux.W.EXITSTATUS(s);
        std.debug.print("falseコマンドが終了しました: {d}\n", .{code});
    } else {
        return error.AbnormalTermination;
    }
}
