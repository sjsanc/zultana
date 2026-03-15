const std = @import("std");
const zultana = @import("zultana");
const cli = @import("cli.zig");
const config = @import("config.zig");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const args = try std.process.argsAlloc(allocator);
    defer std.process.argsFree(allocator, args);

    const config_path = try cli.parseArg(args, "--config", "-c") orelse {
        std.debug.print("--config path required", .{});
        return;
    };

    var conf = try config.parseConfigFile(allocator, config_path);
    defer conf.deinit();

    std.debug.print("{s}", .{ conf.data.content_dir });

    try clearOutputDir(conf.data.output_dir);
}

fn clearOutputDir(output_dir: []const u8) !void {
    std.fs.cwd().deleteTree(output_dir) catch |err| {
        if (err != error.FileNotFound) return err;
    };
    try std.fs.cwd().makePath(output_dir);
} 