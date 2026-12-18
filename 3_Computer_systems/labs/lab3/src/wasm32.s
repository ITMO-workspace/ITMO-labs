    .data
    .org             0x00

code_buf:        .byte  '________________________________________________________________'

jump_buf:        .byte  '________________________________________________________________'

    .data
    .org             0x90

tape:            .word  0, 0, 0, 0, 0, 0, 0, 0, 0, 0
                 .word  0, 0, 0, 0, 0, 0, 0, 0, 0, 0
                 .word  0, 0, 0, 0, 0, 0, 0, 0, 0, 0
tape_end:        .word  0

    .data
    .org             0x700
out_buf:         .byte  0
    .org             0xA00
out_end:         .byte  0

    .text
    .org             0x110

_start:
    .frame () $status
    locals.reserve 1

    i32.const read_code
    call 0, 1
    local.tee $status
    i32.const 0
    i32.ge_s
    if
        local.get $status
        i32.const run_exec
        call 1, 1
        local.set $status
    end

    local.get $status
    i32.const 0
    i32.lt_s
    if
        i32.const 0x84
        local.get $status
        i32.store
    end
    halt

read_code:
    .frame () $ch, $len, $open, $bad
    locals.reserve 4
    i32.const 0
    local.set $len
    i32.const -1
    local.set $open
    i32.const 0
    local.set $bad

    block
        loop
            i32.const 0x80
            i32.load
            local.tee $ch
            i32.const 10
            i32.eq
            br_if 1

            local.get $len
            local.get $ch
            i32.store8

            local.get $ch
            i32.const 91
            i32.ge_s
            if
                local.get $ch
                i32.const 91
                i32.eq
                if
                    local.get $len
                    local.get $open
                    i32.store8 0x40
                    local.get $len
                    local.set $open
                end

                local.get $ch
                i32.const 93
                i32.eq
                if
                    local.get $open
                    i32.const 0
                    i32.lt_s
                    if
                        i32.const 1
                        local.set $bad
                    else
                        local.get $open
                        local.get $open
                        i32.load8_s 0x40
                        local.set $open
                        local.get $len
                        i32.const read_link
                        call 2, 0
                    end
                end
            end

            local.get $len
            i32.const 1
            i32.add
            local.tee $len
            i32.const 64
            i32.lt_s
            br_if 0
        end

        i32.const 0xCCCCCCCC
        return
    end

    local.get $len
    i32.const 0
    i32.store8

    local.get $open
    i32.const 0
    i32.ge_s
    local.get $bad
    i32.or
    if
        i32.const -1
        return
    end
    local.get $len
    return

read_link:
    .frame ($from, $to)
    local.get $from
    local.get $to
    i32.store8 0x40
    local.get $to
    local.get $from
    i32.store8 0x40
    return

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

    block
        block
            loop
                local.get $ip
                i32.const 1
                i32.add
                local.tee $ip
                i32.load8_u
                local.tee $cmd

                i32.const 43
                i32.eq
                if
                    local.get $cell
                    i32.const 1
                    i32.add
                    local.tee $cell
                    i32.const 0x80000000
                    i32.eq
                    br_if 2
                    br 0
                end

                local.get $cmd
                i32.const 45
                i32.eq
                if
                    local.get $cell
                    i32.const 1
                    i32.sub
                    local.tee $cell
                    i32.const 0x7FFFFFFF
                    i32.eq
                    br_if 2
                    br 0
                end

                local.get $cmd
                i32.const 62
                i32.eq
                if
                    local.get $dp
                    local.get $cell
                    i32.store
                    local.get $dp
                    i32.const 4
                    i32.add
                    local.tee $dp
                    i32.const tape_end
                    i32.eq
                    br_if 1
                    local.get $dp
                    i32.load
                    local.set $cell
                    br 0
                end

                local.get $cmd
                i32.const 60
                i32.eq
                if
                    local.get $dp
                    i32.const tape
                    i32.eq
                    br_if 1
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
                i32.const 93
                i32.eq
                if
                    local.get $cell
                    if
                        local.get $ip
                        i32.load8_u 0x40
                        local.set $ip
                    end
                    br 0
                end

                local.get $cmd
                i32.const 91
                i32.eq
                if
                    local.get $cell
                    i32.eqz
                    if
                        local.get $ip
                        i32.load8_u 0x40
                        local.set $ip
                    end
                    br 0
                end

                local.get $cmd
                i32.const 46
                i32.eq
                if
                    local.get $out
                    local.get $cell
                    i32.store8
                    local.get $out
                    i32.const 1
                    i32.add
                    local.tee $out
                    i32.const out_end
                    i32.eq
                    br_if 2
                    br 0
                end

                local.get $cmd
                i32.const 44
                i32.eq
                if
                    local.get $cell
                    i32.const 0xFFFFFF00
                    i32.and
                    i32.const 0x80
                    i32.load
                    i32.const 0xFF
                    i32.and
                    i32.or
                    local.set $cell
                    br 0
                end

                local.get $cmd
                i32.const 32
                i32.eq
                br_if 0
                local.get $cmd
                i32.const 9
                i32.eq
                br_if 0
                local.get $cmd
                i32.const 13
                i32.eq
                br_if 0

                local.get $ip
                local.get $len
                i32.eq
                if
                    local.get $out
                    i32.const run_flush
                    call 1, 0
                    i32.const 0
                    return
                end
                br 1
            end
        end
        i32.const -1
        return
    end
    i32.const 0xCCCCCCCC
    return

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
            br_if 1

            i32.const 0x84
            local.get $ptr
            i32.load8_u
            i32.store

            local.get $ptr
            i32.const 1
            i32.add
            local.set $ptr
            br 0
        end
    end
    return