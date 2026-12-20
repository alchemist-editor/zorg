const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    const file = try std.Io.Dir.cwd().openFile(init.io, args[1], .{});
    defer file.close(init.io);
    var header: std.macho.mach_header_64 = undefined;
    _ = try file.readPositionalAll(init.io, std.mem.asBytes(&header), 0);
    if (header.filetype != std.macho.MH_OBJECT) return error.NotAnObject;
    if (header.flags & std.macho.MH_SUBSECTIONS_VIA_SYMBOLS == 0) return error.NoSubsections;
}
