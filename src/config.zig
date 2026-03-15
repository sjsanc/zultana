const std = @import("std");
const toml = @import("toml");

pub const RawConfig = struct {
    // The directory containing your markdown files
    content_dir: []const u8,

    // The target directory for generated build files  
    output_dir: []const u8,

    // Directory for static files (images, css)
    static_dir: []const u8,

    // Directory containing template HTML files
    template_dir: []const u8,

    // Site metadata (for RSS)
    title: []const u8,
    url: []const u8,
    author: []const u8,

    // List of page metadata to use when building
    pages: []const Page,

    pub fn deinit(self: *Config) void {
        self.arena.deinit();
    }
};

pub const Page = struct {
    src: []const u8,
    out: []const u8,
    path: []const u8,
    list: bool = false,
};

// Wrap the RawConfig as arena can't be parsed by zig-toml
pub const Config = struct {
    arena: std.heap.ArenaAllocator,
    data: RawConfig,
    
    pub fn deinit(self: *Config) void {
        self.arena.deinit();
    }
};

pub fn parseConfigFile(backing: std.mem.Allocator, config_file_path: []const u8) !Config {
    var parser = toml.Parser(RawConfig).init(backing);
    const content = try std.fs.cwd().readFileAlloc(backing, config_file_path, 1024 * 1024);
    defer backing.free(content);

    const result = try parser.parseString(content);
    defer result.deinit();

    var arena = std.heap.ArenaAllocator.init(backing);
    const aa = arena.allocator();

    const pages = try aa.alloc(Page, result.value.pages.len);
    for (result.value.pages, 0..) |page, i| {
        pages[i] = .{
            .src = try aa.dupe(u8, page.src),
            .out = try aa.dupe(u8, page.out),
            .path = try aa.dupe(u8, page.path),
            .list = page.list,
        };
    }

    return .{
        .arena = arena,
        .data = .{ 
            .content_dir = try aa.dupe(u8, result.value.content_dir),
            .output_dir = try aa.dupe(u8, result.value.output_dir),
            .static_dir = try aa.dupe(u8, result.value.static_dir),
            .template_dir = try aa.dupe(u8, result.value.template_dir),
            .title = try aa.dupe(u8, result.value.title),
            .url = try aa.dupe(u8, result.value.url),
            .author = try aa.dupe(u8, result.value.author),
            .pages = pages,
        }
    };
}
