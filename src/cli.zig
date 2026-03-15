const std = @import("std");

pub fn parseArg(args: []const [:0]const u8, key_long: []const u8, key_short: []const u8) !?[]const u8 {
    var value: ?[]const u8 = null;
    var i: usize = 1;
    while (i < args.len) : (i += 1) {
        if (std.mem.eql(u8, args[i], key_short) or std.mem.eql(u8, args[i], key_long)) {
            i += 1;
            if (i < args.len) {
                value = args[i];
            }
        }
    }
    return value;
}