const std = @import("std");

pub fn build(b: *std.Build) void {
    const test_step = b.step("test", "Test it");
    b.default_step = test_step;

    const host = b.graph.host.result;
    if (host.os.tag != .macos or host.cpu.arch != .aarch64) return;

    // An input object's branch that is too far for one `bl` goes through the thunk that ends
    // its group of atoms, so a group may only be as long as a branch reaches. `far.s` has a
    // function that calls libc, then 122 MiB, then one atom of 9 MiB: larger than the margin
    // kept for the thunk. If that atom joins the first group, the thunk is 131 MiB from the
    // call ("failed to resolve relocations and write atoms: Overflow").
    {
        const compile = b.addSystemCommand(&.{ b.graph.zig_exe, "build-exe", "-fno-llvm", "-lc" });
        compile.setName("compile thunk_reach");
        compile.addFileArg(b.path("far.s"));
        compile.addFileArg(b.path("main.c"));
        const exe = compile.addPrefixedOutputFileArg("-femit-bin=", "thunk_reach");

        const run = std.Build.Step.Run.create(b, "run thunk_reach");
        run.addFileArg(exe);
        run.expectExitCode(0);
        test_step.dependOn(&run.step);
    }

    // An object of Zig code says that it may be split at its symbols
    // (`MH_SUBSECTIONS_VIA_SYMBOLS`), so the program it is linked into gets thunks between its
    // functions and not one atom of all of them.
    {
        const compile = b.addSystemCommand(&.{ b.graph.zig_exe, "build-obj", "-fno-llvm" });
        compile.setName("compile subsections object");
        compile.addFileArg(b.path("lib.zig"));
        const obj = compile.addPrefixedOutputFileArg("-femit-bin=", "lib.o");

        const check = b.addSystemCommand(&.{ b.graph.zig_exe, "run", "-fno-llvm" });
        check.setName("check subsections object");
        check.addFileArg(b.path("check.zig"));
        check.addArg("--");
        check.addFileArg(obj);
        check.expectExitCode(0);
        test_step.dependOn(&check.step);

        // A thread-local of that object keeps its symbol in the program the object is linked
        // into, also when its name starts with `l` (`ltls.counter`), an assembler's label to a
        // linker if it had no underscore before it.
        const link = b.addSystemCommand(&.{ b.graph.zig_exe, "build-exe", "-fno-llvm", "-lc" });
        link.setName("link subsections object");
        link.addFileArg(b.path("tls_main.c"));
        link.addFileArg(obj);
        const exe = link.addPrefixedOutputFileArg("-femit-bin=", "tls_main");

        const run = std.Build.Step.Run.create(b, "run tls_main");
        run.addFileArg(exe);
        run.expectExitCode(0);
        test_step.dependOn(&run.step);

        const symbol = b.addSystemCommand(&.{ b.graph.zig_exe, "run", "-fno-llvm" });
        symbol.setName("check thread-local symbol");
        symbol.addFileArg(b.path("check.zig"));
        symbol.addArg("--");
        symbol.addFileArg(exe);
        symbol.addArg("_ltls.counter");
        symbol.expectExitCode(0);
        test_step.dependOn(&symbol.step);
    }
}
