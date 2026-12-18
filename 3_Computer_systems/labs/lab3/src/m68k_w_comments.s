.data

pattern_buf:     .byte  '________________________________' ; line buffer for the pattern (0x20 bytes, starts at 0x00)
text_buf:        .byte  '________________________________' ; line buffer for the text (0x20 bytes)

input_addr:      .word  0x80                 ; address of the input port
output_addr:     .word  0x84                 ; address of the output port
stack_top:       .word  0x800                ; initial value of the stack pointer
overflow_value:  .word  0xCCCCCCCC           ; result if a line does not fit into its buffer
line_max_len:    .word  31                   ; max characters in a line (0x20 buffer minus the terminating '\0')

    .text
    .org     0x88                            ; first free address after the I/O ports (0x80..0x87)

_start:
    movea.l  stack_top, A7                   ; A7 <- address of the stack_top constant
    movea.l  (A7), A7                        ; A7 <- stack pointer
    movea.l  input_addr, A5                  ; A5 <- address of the input_addr constant
    movea.l  (A5), A5                        ; A5 <- input port
    movea.l  output_addr, A4                 ; A4 <- address of the output_addr constant
    movea.l  (A4), A4                        ; A4 <- output port

    move.l   pattern_buf, D0                 ; D0 <- buffer for the pattern
    jsr      read_line                       ; read the pattern, D0 <- 1 on success, 0 on overflow
    cmp.l    0, D0                           ; was the line too long?
    beq      overflow                        ; yes -> report the overflow

    move.l   text_buf, D0                    ; D0 <- buffer for the text
    jsr      read_line                       ; read the text, D0 <- 1 on success, 0 on overflow
    cmp.l    0, D0                           ; was the line too long?
    beq      overflow                        ; yes -> report the overflow

    move.l   pattern_buf, D0                 ; D0 <- pattern
    move.l   text_buf, D1                    ; D1 <- text
    jsr      glob_match                      ; D0 <- 1 if the text matches, otherwise 0
    jmp      output_result                   ; D0 is the answer

overflow:
    movea.l  overflow_value, A0              ; A0 <- address of the overflow_value constant
    move.l   (A0), D0                        ; D0 <- error value

output_result:
    move.l   D0, (A4)                        ; output <- D0
    halt                                     ; the only halt

read_line:                                   ; D0 <- buffer, returns D0 = 1 (ok) or 0 (overflow)
    move.l   D3, -(A7)                       ; save D3
    movea.l  D0, A2                          ; A2 <- buffer
    clr.l    D3                              ; D3 <- 0, number of stored characters
    movea.l  line_max_len, A3                ; A3 <- address of the line_max_len constant
    move.l   (A3), D2                        ; D2 <- max characters in a line

read_line_loop:
    move.l   (A5), D1                        ; D1 <- next input character
    cmp.l    '\n', D1                        ; end of line?
    beq      read_line_done
    cmp.l    D2, D3                          ; buffer is full?
    beq      read_line_overflow
    move.b   D1, 0(A2,D3)                    ; buffer[D3] <- character
    add.l    1, D3                           ; D3 += 1
    jmp      read_line_loop

read_line_done:
    move.b   '\0', 0(A2,D3)                  ; buffer[D3] <- terminating '\0'
    move.l   1, D0                           ; D0 <- ok
    jmp      read_line_return

read_line_overflow:
    clr.l    D0                              ; D0 <- overflow

read_line_return:
    move.l   (A7)+, D3                       ; restore D3
    rts

glob_match:                                  ; D0 <- pattern, D1 <- text, returns D0 = 1 (match) or 0
    link     A6, -8                          ; frame with two locals
    move.l   D0, -4(A6)                      ; local 1 <- pattern pointer
    move.l   D1, -8(A6)                      ; local 2 <- text pointer

    movea.l  D0, A0                          ; A0 <- pattern pointer
    move.b   (A0), D2                        ; D2 <- pattern character
    cmp.b    '\0', D2                        ; end of the pattern?
    beq      glob_match_pattern_end
    cmp.b    '*', D2                         ; star?
    beq      glob_match_star

    movea.l  D1, A1                          ; A1 <- text pointer
    move.b   (A1), D3                        ; D3 <- text character
    cmp.b    '\0', D3                        ; end of the text?
    beq      glob_match_fail
    cmp.b    '?', D2                         ; any single character?
    beq      glob_match_next
    cmp.b    D3, D2                          ; same character?
    bne      glob_match_fail

glob_match_next:
    move.l   -4(A6), D0                      ; D0 <- pattern pointer
    add.l    1, D0                           ; next pattern character
    move.l   -8(A6), D1                      ; D1 <- text pointer
    add.l    1, D1                           ; next text character
    jsr      glob_match                      ; match the rest
    jmp      glob_match_return

glob_match_star:
    move.l   -4(A6), D0                      ; D0 <- pattern pointer
    add.l    1, D0                           ; skip the star
    move.l   -8(A6), D1                      ; D1 <- text pointer
    jsr      glob_match                      ; star matches an empty sequence?
    cmp.l    0, D0
    bne      glob_match_return               ; yes -> match

    move.l   -8(A6), D1                      ; D1 <- text pointer
    movea.l  D1, A1                          ; A1 <- text pointer
    move.b   (A1), D3                        ; D3 <- text character
    cmp.b    '\0', D3                        ; end of the text?
    beq      glob_match_fail                 ; nothing left for the star to consume
    add.l    1, D1                           ; star consumes one character
    move.l   -4(A6), D0                      ; D0 <- the same pattern (with the star)
    jsr      glob_match
    jmp      glob_match_return

glob_match_pattern_end:
    movea.l  D1, A1                          ; A1 <- text pointer
    move.b   (A1), D3                        ; D3 <- text character
    cmp.b    '\0', D3                        ; end of the text too?
    bne      glob_match_fail                 ; no -> not matched

    move.l   1, D0                           ; D0 <- match
    jmp      glob_match_return

glob_match_fail:
    clr.l    D0                              ; D0 <- no match

glob_match_return:
    unlk     A6                              ; remove the frame
    rts