    .data
.org             0x00

pattern_buf:     .byte  '________________________________'
text_buf:        .byte  '________________________________'

    .text
    .org     0x100

_start:
    movea.l  0x800, A7
    movea.l  0x80, A5
    movea.l  0x84, A4

    move.l   pattern_buf, D0
    jsr      read_line
    cmp.l    0, D0
    beq      overflow

    move.l   text_buf, D0
    jsr      read_line
    cmp.l    0, D0
    beq      overflow

    move.l   pattern_buf, D0
    move.l   text_buf, D1
    jsr      glob_match
    move.l   D0, (A4)
    halt

overflow:
    move.l   0xCCCCCCCC, (A4)
    halt

read_line:
    move.l   D3, -(A7)
    movea.l  D0, A2
    clr.l    D3

read_line_loop:
    move.l   (A5), D1
    cmp.l    0x0A, D1
    beq      read_line_done
    cmp.l    31, D3
    beq      read_line_overflow
    move.b   D1, 0(A2,D3)
    add.l    1, D3
    jmp      read_line_loop

read_line_done:
    move.b   0, 0(A2,D3)
    move.l   1, D0
    jmp      read_line_return

read_line_overflow:
    clr.l    D0

read_line_return:
    move.l   (A7)+, D3
    rts

glob_match:
    link     A6, -8
    move.l   D0, -4(A6)
    move.l   D1, -8(A6)

    movea.l  D0, A0
    move.b   (A0), D2
    cmp.b    0, D2
    beq      glob_match_pattern_end
    cmp.b    '*' , D2
    beq      glob_match_star

    movea.l  D1, A1
    move.b   (A1), D3
    cmp.b    0, D3
    beq      glob_match_fail
    cmp.b    '?' , D2
    beq      glob_match_next
    cmp.b    D3, D2
    bne      glob_match_fail

glob_match_next:
    move.l   -4(A6), D0
    add.l    1, D0
    move.l   -8(A6), D1
    add.l    1, D1
    jsr      glob_match
    jmp      glob_match_return

glob_match_star:
    move.l   -4(A6), D0
    add.l    1, D0
    move.l   -8(A6), D1
    jsr      glob_match
    cmp.l    0, D0
    bne      glob_match_return

    move.l   -8(A6), D1
    movea.l  D1, A1
    move.b   (A1), D3
    cmp.b    0, D3
    beq      glob_match_fail
    add.l    1, D1
    move.l   -4(A6), D0
    jsr      glob_match
    jmp      glob_match_return

glob_match_pattern_end:
    movea.l  D1, A1
    move.b   (A1), D3
    cmp.b    0, D3
    bne      glob_match_fail

    move.l   1, D0
    jmp      glob_match_return

glob_match_fail:
    clr.l    D0

glob_match_return:
    unlk     A6
    rts
