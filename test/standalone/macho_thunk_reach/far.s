    .section __TEXT,__text,regular,pure_instructions
    .globl _near_start
    .p2align 2
_near_start:
    stp x29, x30, [sp, #-16]!
    bl _getpid
    ldp x29, x30, [sp], #16
    ret

    .globl _pad_a
    .p2align 2
_pad_a:
    .space 0x7a00000

    .globl _pad_b
    .p2align 2
_pad_b:
    .space 0x900000

    .subsections_via_symbols
