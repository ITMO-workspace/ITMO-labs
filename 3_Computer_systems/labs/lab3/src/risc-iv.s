    .data

input_addr:      .word  0x80
output_addr:     .word  0x84

    .text
    .org     0x90

_start:
    lui      t0, %hi(input_addr)
    addi     t0, t0, %lo(input_addr)
    lw       t0, 0(t0)
    lw       a0, 0(t0)

    lui      sp, %hi(0x800)
    addi     sp, sp, %lo(0x800)

    jal      ra, sum_odd_n

    lui      t0, %hi(output_addr)
    addi     t0, t0, %lo(output_addr)
    lw       t0, 0(t0)
    sw       a0, 0(t0)

    halt

sum_odd_n:
    addi     sp, sp, -4
    sw       ra, 0(sp)

    slti     t0, a0, 1
    bnez     t0, sum_odd_n_not_in_domain

    jal      ra, sum_odd_n_count
    jal      ra, sum_odd_n_square
    j        sum_odd_n_return

sum_odd_n_not_in_domain:
    addi     a0, zero, -1

sum_odd_n_return:
    lw       ra, 0(sp)
    addi     sp, sp, 4
    jalr     zero, ra, 0

sum_odd_n_count:
    addi     a0, a0, 1
    srli     a0, a0, 1
    jalr     zero, ra, 0

sum_odd_n_square:
    addi     sp, sp, -4
    sw       ra, 0(sp)

    mulh     t0, a0, a0
    mul      a0, a0, a0
    bnez     t0, sum_odd_n_square_overflow
    blt      a0, zero, sum_odd_n_square_overflow
    j        sum_odd_n_square_return

sum_odd_n_square_overflow:
    jal      ra, sum_odd_n_overflow

sum_odd_n_square_return:
    lw       ra, 0(sp)
    addi     sp, sp, 4
    jalr     zero, ra, 0

sum_odd_n_overflow:
    lui      a0, %hi(0xCCCCCCCC)
    addi     a0, a0, %lo(0xCCCCCCCC)
    jalr     zero, ra, 0
