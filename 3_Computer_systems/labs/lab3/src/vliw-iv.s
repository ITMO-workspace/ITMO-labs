    .text
    .org     0x100

_start:
    addi t0, zero, 0x80   / addi t1, zero, 0x84   / nop                 / nop
    mv a2, zero           / mv a3, zero           / lw a0, 0(t0)        / blt a0, zero, bad_input
    mv a6, zero           / mv a7, zero           / nop                 / beqz a0, finish

loop:
    addi a0, a0, -1       / or a6, a6, a3         / lw a1, 0(t0)        / nop
    mul a4, a1, a1        / mulh a5, a1, a1       / nop                 / nop
    add a2, a2, a1        / add a3, a3, a4        / nop                 / nop
    or a6, a6, a4         / or a7, a7, a5         / nop                 / bnez a0, loop

finish:
    or a6, a6, a3         / nop                   / nop                 / bnez a7, overflow
    nop                   / nop                   / nop                 / blt a6, zero, overflow
    nop                   / nop                   / sw a2, 0(t1)        / nop
    nop                   / nop                   / sw a3, 0(t1)        / halt

bad_input:
    addi t2, zero, -1     / nop                   / nop                 / j write_error

overflow:
    lui t2, 0xCCCCD       / nop                   / nop                 / nop
    addi t2, t2, -820     / nop                   / nop                 / nop

write_error:
    nop                   / nop                   / sw t2, 0(t1)        / halt