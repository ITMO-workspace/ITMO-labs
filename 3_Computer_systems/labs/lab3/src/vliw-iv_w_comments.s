; sum_and_sum_squares, VLIW-IV
;
; Input  (port 0x80): N, x1, ..., xN
; Output (port 0x84): sum(x), sum(x*x)
;                     -1          if N < 0
;                     0xCCCCCCCC  if a result does not fit in a signed 32-bit word
;
; Bundle layout:  ALU1 / ALU2 / MEM / CTRL
; ALU1, ALU2 and MEM run in random order, so inside one bundle no slot reads
; a register that another slot writes. CTRL runs last and sees the new values.
;
; Why `sum` needs no overflow check of its own:
;   for integers |x| <= x*x, so |sum(x)| <= sum(x*x).
;   If the sum of squares fits in 32 bits, the sum fits too.
;
; Registers:
;   t0 - input port address        a4 - x*x, low word
;   t1 - output port address       a5 - x*x, high word
;   a0 - elements left             a6 - overflow flags: sign bit set => overflow
;   a1 - current element x         a7 - OR of all high words: != 0 => overflow
;   a2 - sum(x)                    t2 - error code
;   a3 - sum(x*x)

    .text
    .org     0x100                              ; keep code away from ports 0x80 and 0x84

_start:
    addi t0, zero, 0x80   / addi t1, zero, 0x84   / nop                 / nop
    mv a2, zero           / mv a3, zero           / lw a0, 0(t0)        / blt a0, zero, bad_input
    mv a6, zero           / mv a7, zero           / nop                 / beqz a0, finish

; One element per 4 bundles; all 8 ALU slots are busy.
; The check of a3 is delayed to the next iteration, where it shares
; a bundle with the load (software pipelining).
loop:
    ; load x, count it, check the sum of squares of the previous iteration
    addi a0, a0, -1       / or a6, a6, a3         / lw a1, 0(t0)        / nop
    ; 64-bit square of x
    mul a4, a1, a1        / mulh a5, a1, a1       / nop                 / nop
    ; two independent accumulations
    add a2, a2, a1        / add a3, a3, a4        / nop                 / nop
    ; remember overflow of this square: bit 31 of the low word or a non-zero high word
    or a6, a6, a4         / or a7, a7, a5         / nop                 / bnez a0, loop

finish:
    ; check the sum of squares made by the last iteration
    or a6, a6, a3         / nop                   / nop                 / bnez a7, overflow
    nop                   / nop                   / nop                 / blt a6, zero, overflow
    ; both results fit: one memory slot, so two bundles for two words
    nop                   / nop                   / sw a2, 0(t1)        / nop
    nop                   / nop                   / sw a3, 0(t1)        / halt

bad_input:
    addi t2, zero, -1     / nop                   / nop                 / j write_error

overflow:
    ; t2 = 0xCCCCCCCC = (0xCCCCD << 12) - 820
    lui t2, 0xCCCCD       / nop                   / nop                 / nop
    addi t2, t2, -820     / nop                   / nop                 / nop

write_error:
    nop                   / nop                   / sw t2, 0(t1)        / halt