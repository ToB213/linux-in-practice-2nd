const linux = @import("std").os.linux;

pub fn main() !void {
    while (true) {
        _ = linux.getpid();
    }
}
