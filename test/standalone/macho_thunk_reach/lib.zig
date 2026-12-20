const ltls = @import("ltls.zig");

export fn one() u32 {
    return two() + 1;
}

export fn two() u32 {
    return 2;
}

export fn bump() u32 {
    ltls.counter += 1;
    return ltls.counter;
}
