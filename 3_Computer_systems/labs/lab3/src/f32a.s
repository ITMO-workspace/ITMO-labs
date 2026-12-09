    .data

input_addr:      .word  0x80
output_addr:     .word  0x84

    .text
    .org 0x90

_start:
    @p input_addr a! @

    count_ones

    @p output_addr a! !
    halt

count_ones:
    count_ones_reset
count_ones_while:
    dup
    if count_ones_finish

    count_ones_clear_lowest_bit
    count_ones_increment

    count_ones_while ;

count_ones_finish:
    drop
    count_ones_result
    ;

count_ones_reset:
    0 a!
    ;

count_ones_clear_lowest_bit:
    dup
    -1 +
    and
    ;

count_ones_increment:
    a 1 + a!
    ;

count_ones_result:
    a
    ;
