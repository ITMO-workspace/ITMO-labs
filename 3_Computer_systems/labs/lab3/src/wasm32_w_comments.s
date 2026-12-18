; Brainfuck interpreter for wrench wasm32
    ;
    ; Input  (port 0x80): a program line terminated by '\n', then data for ','.
    ; Output (port 0x84): bytes written by '.', or a single error word:
    ;   -1          unmatched bracket, unknown command, pointer out of bounds
    ;   0xCCCCCCCC  line longer than 63 chars, cell overflow, output overflow
    ;
    ; Call tree:
    ;   _start
    ;   |-- read_code        read the line and pair the brackets
    ;   |   `-- read_link    store one bracket pair
    ;   `-- run_exec         execute the program
    ;       `-- run_flush    print the buffered output
    ;
    ; Label prefixes (read_, run_) show which stage a function belongs to.
    ;
    ; Comments on the right show the operand stack, top first, as `a:b`.

    .data
    .org             0x00

    ; Program text. It starts at address 0, so an index into the program
    ; is also the address of that character.
code_buf:        .byte  '________________________________________________________________'

    ; jump_buf[i] = index of the bracket that matches the bracket at i.
    ; It starts at 0x40, so it is read as `i32.load8_u 0x40` from index i.
jump_buf:        .byte  '________________________________________________________________'

    ; 0x80..0x87 are the I/O ports, so the next data goes above them.
    .data
    .org             0x90

    ; 30 cells of 32 bits, all zero: 0x90..0x107
tape:            .word  0, 0, 0, 0, 0, 0, 0, 0, 0, 0
                 .word  0, 0, 0, 0, 0, 0, 0, 0, 0, 0
                 .word  0, 0, 0, 0, 0, 0, 0, 0, 0, 0
tape_end:        .word  0                    ; first address past the tape

    ; Output is collected here and printed only if the whole run succeeds.
    .data
    .org             0x700
out_buf:         .byte  0                    ; the buffer spans 0x700..0x9FF
    .org             0xA00
out_end:         .byte  0                    ; reaching this address = overflow

    .text
    .org             0x110

    ; ------------------------------------------------------------------
    ; _start
    ; $status holds the program length (>= 0) after reading, then the
    ; result of the run: 0 = success, negative = the error word to print.
    ; ------------------------------------------------------------------
_start:
    .frame () $status
    locals.reserve 1

    i32.const read_code
    call 0, 1                                ; length | error
    local.tee $status
    i32.const 0
    i32.ge_s
    if                                       ; the line was accepted
        local.get $status                    ; len
        i32.const run_exec
        call 1, 1                            ; 0 | error
        local.set $status
    end

    local.get $status
    i32.const 0
    i32.lt_s
    if                                       ; report -1 or 0xCCCCCCCC
        i32.const 0x84
        local.get $status
        i32.store
    end
    halt

    ; ------------------------------------------------------------------
    ; read_code() -> length | -1 | 0xCCCCCCCC
    ;
    ; Reads the line into code_buf and pairs the brackets in the same pass.
    ; Unmatched '[' form a linked list: $open is the latest one, and
    ; jump_buf[$open] holds the previous one (-1 ends the list). So no
    ; separate bracket stack is needed.
    ; A bracket error is only remembered in $bad: the whole line must be
    ; consumed first, and "line too long" has priority over it.
    ; ------------------------------------------------------------------
read_code:
    .frame () $ch, $len, $open, $bad
    locals.reserve 4                         ; locals are NOT zeroed
    i32.const 0
    local.set $len
    i32.const -1
    local.set $open
    i32.const 0
    local.set $bad

    block                                    ; left when '\n' is read
        loop
            i32.const 0x80
            i32.load                         ; one character per load
            local.tee $ch
            i32.const 10                     ; '\n'
            i32.eq
            br_if 1

            local.get $len
            local.get $ch
            i32.store8                       ; code_buf[len] = ch

            ; All other commands are below '[' (91), so for them this
            ; single comparison is the whole bracket check.
            local.get $ch
            i32.const 91
            i32.ge_s
            if
                local.get $ch
                i32.const 91                 ; '['
                i32.eq
                if                           ; push onto the list
                    local.get $len
                    local.get $open
                    i32.store8 0x40          ; jump_buf[len] = open
                    local.get $len
                    local.set $open
                end

                local.get $ch
                i32.const 93                 ; ']'
                i32.eq
                if
                    local.get $open
                    i32.const 0
                    i32.lt_s
                    if                       ; ']' without '['
                        i32.const 1
                        local.set $bad
                    else
                        local.get $open      ; open        (1st argument)
                        local.get $open
                        i32.load8_s 0x40     ; prev:open   (signed, -1 ok)
                        local.set $open      ; open        pop the list
                        local.get $len       ; len:open    (2nd argument)
                        i32.const read_link
                        call 2, 0
                    end
                end
            end

            local.get $len
            i32.const 1
            i32.add
            local.tee $len
            i32.const 64                     ; buffer size 0x40
            i32.lt_s
            br_if 0                          ; next character
        end

        ; 64 characters and no '\n': exactly 64 have been consumed
        i32.const 0xCCCCCCCC
        return
    end

    local.get $len
    i32.const 0
    i32.store8                               ; terminator: code_buf[len] = 0

    local.get $open
    i32.const 0
    i32.ge_s                                 ; some '[' is still open
    local.get $bad
    i32.or
    if
        i32.const -1
        return
    end
    local.get $len
    return

    ; ------------------------------------------------------------------
    ; read_link(open, close): make two brackets point at each other
    ; ------------------------------------------------------------------
read_link:
    .frame ($from, $to)
    local.get $from
    local.get $to
    i32.store8 0x40                          ; jump_buf[from] = to
    local.get $to
    local.get $from
    i32.store8 0x40                          ; jump_buf[to] = from
    return

    ; ------------------------------------------------------------------
    ; run_exec(len) -> 0 | -1 | 0xCCCCCCCC
    ;
    ; $ip    index of the current command (advanced before each fetch)
    ; $cell  cached value of the current cell; written back on '>' and '<'
    ; $dp    address of the current cell
    ; $out   next free byte in out_buf
    ;
    ; Branch depths inside the loop (`if` does not count):
    ;   0 = loop (next command), 1 = error exit, 2 = overflow exit
    ; The most frequent commands are tested first to save instructions.
    ; ------------------------------------------------------------------
run_exec:
    .frame ($len) $ip, $cmd, $cell, $dp, $out
    locals.reserve 5
    i32.const -1
    local.set $ip
    i32.const 0
    local.set $cell
    i32.const tape
    local.set $dp
    i32.const out_buf
    local.set $out

    block                                    ; overflow exit
        block                                ; error exit
            loop
                local.get $ip
                i32.const 1
                i32.add
                local.tee $ip
                i32.load8_u                  ; code_buf[++ip]
                local.tee $cmd

                i32.const 43                 ; '+'
                i32.eq
                if
                    local.get $cell
                    i32.const 1
                    i32.add
                    local.tee $cell
                    i32.const 0x80000000     ; wrapped past INT32_MAX?
                    i32.eq
                    br_if 2
                    br 0
                end

                local.get $cmd
                i32.const 45                 ; '-'
                i32.eq
                if
                    local.get $cell
                    i32.const 1
                    i32.sub
                    local.tee $cell
                    i32.const 0x7FFFFFFF     ; wrapped past INT32_MIN?
                    i32.eq
                    br_if 2
                    br 0
                end

                local.get $cmd
                i32.const 62                 ; '>'
                i32.eq
                if
                    local.get $dp
                    local.get $cell
                    i32.store                ; save the current cell
                    local.get $dp
                    i32.const 4
                    i32.add
                    local.tee $dp
                    i32.const tape_end
                    i32.eq
                    br_if 1                  ; past the last cell
                    local.get $dp
                    i32.load
                    local.set $cell
                    br 0
                end

                local.get $cmd
                i32.const 60                 ; '<'
                i32.eq
                if
                    local.get $dp
                    i32.const tape
                    i32.eq
                    br_if 1                  ; before the first cell
                    local.get $dp
                    local.get $cell
                    i32.store
                    local.get $dp
                    i32.const 4
                    i32.sub
                    local.tee $dp
                    i32.load
                    local.set $cell
                    br 0
                end

                local.get $cmd
                i32.const 93                 ; ']'
                i32.eq
                if
                    local.get $cell
                    if                       ; cell != 0: repeat the loop
                        local.get $ip
                        i32.load8_u 0x40     ; ip = matching '[', and the
                        local.set $ip        ;   next fetch steps past it
                    end
                    br 0
                end

                local.get $cmd
                i32.const 91                 ; '['
                i32.eq
                if
                    local.get $cell
                    i32.eqz
                    if                       ; cell == 0: skip the loop
                        local.get $ip
                        i32.load8_u 0x40     ; ip = matching ']'
                        local.set $ip
                    end
                    br 0
                end

                local.get $cmd
                i32.const 46                 ; '.'
                i32.eq
                if
                    local.get $out
                    local.get $cell
                    i32.store8               ; keeps only the low byte
                    local.get $out
                    i32.const 1
                    i32.add
                    local.tee $out
                    i32.const out_end
                    i32.eq
                    br_if 2                  ; output buffer is full
                    br 0
                end

                local.get $cmd
                i32.const 44                 ; ','
                i32.eq
                if
                    local.get $cell
                    i32.const 0xFFFFFF00
                    i32.and                  ; keep the upper 24 bits
                    i32.const 0x80
                    i32.load
                    i32.const 0xFF
                    i32.and
                    i32.or                   ; replace the low byte
                    local.set $cell
                    br 0
                end

                ; whitespace is ignored
                local.get $cmd
                i32.const 32                 ; ' '
                i32.eq
                br_if 0
                local.get $cmd
                i32.const 9                  ; '\t'
                i32.eq
                br_if 0
                local.get $cmd
                i32.const 13                 ; '\r'
                i32.eq
                br_if 0

                ; either the end of the program or an unknown command
                local.get $ip
                local.get $len
                i32.eq
                if
                    local.get $out
                    i32.const run_flush
                    call 1, 0
                    i32.const 0              ; success
                    return
                end
                br 1                         ; unknown command
            end
        end
        i32.const -1
        return
    end
    i32.const 0xCCCCCCCC
    return

    ; ------------------------------------------------------------------
    ; run_flush(end): print out_buf[0 .. end) to the output port
    ; ------------------------------------------------------------------
run_flush:
    .frame ($end) $ptr
    locals.reserve 1
    i32.const out_buf
    local.set $ptr

    block
        loop
            local.get $ptr
            local.get $end
            i32.eq
            br_if 1                          ; while (ptr != end)

            i32.const 0x84
            local.get $ptr
            i32.load8_u                      ; byte:0x84
            i32.store

            local.get $ptr
            i32.const 1
            i32.add
            local.set $ptr
            br 0
        end
    end
    return