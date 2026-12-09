    .data
.org             0x00

buf:             .byte  '________________________________'
buf_pad:         .word  0

const_1:         .word  1
const_2:         .word  2
const_4:         .word  4
const_newline:   .word  0x0A
const_fill:      .word  0x5F5F5F00
const_overflow:  .word  0xCCCCCCCC

stack_base:      .word  0x300
stack_limit:     .word  0x37C

char:            .word  0
sp:              .word  0
buf_wptr:        .word  0

    .text
    .org         0x90

_start:
    load_addr    stack_base
    store_addr   sp

read_loop:
    load_addr    0x80
    store_addr   char
    sub          const_newline
    beqz         read_done

    load_addr    sp
    sub          stack_limit
    beqz         overflow

    load_addr    char
    store_ind    sp
    load_addr    sp
    add          const_4
    store_addr   sp
    jmp          read_loop

read_done:
    load_addr    sp
    sub          stack_base
    shiftr       const_2
    or           const_fill
    store_addr   buf

    load_imm     buf
    add          const_1
    store_addr   buf_wptr

    load_addr    sp
    sub          const_4
    store_addr   sp

write_loop:
    load_addr    sp
    sub          stack_base
    bltz         write_done

    load_addr    sp
    load_acc
    store_addr   0x84
    or           const_fill
    store_ind    buf_wptr

    load_addr    buf_wptr
    add          const_1
    store_addr   buf_wptr

    load_addr    sp
    sub          const_4
    store_addr   sp
    jmp          write_loop

write_done:
    halt

overflow:
    load_addr    const_overflow
    store_addr   0x84
    halt
