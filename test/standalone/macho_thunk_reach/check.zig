//! `check OBJECT`: the Mach-O object may be split at its symbols.
//! `check FILE NAME`: the file's string table has the symbol name.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);
    const bytes = try std.Io.Dir.cwd().readFileAlloc(init.io, args[1], arena, .unlimited);
    if (args.len > 2) {
        const name = try std.fmt.allocPrint(arena, "\x00{s}\x00", .{args[2]});
        if (std.mem.indexOf(u8, bytes, name) == null) return error.NoSuchSymbol;
        return;
    }
    const header: *align(1) const std.macho.mach_header_64 = @ptrCast(bytes.ptr);
    if (header.filetype != std.macho.MH_OBJECT) return error.NotAnObject;
    if (header.flags & std.macho.MH_SUBSECTIONS_VIA_SYMBOLS == 0) return error.NoSubsections;
}
