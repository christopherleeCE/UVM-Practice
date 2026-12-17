#maybe need 0 2 1 0 progresion with a stall pipe???
.text
ori $v0, $v0, 7
begin:
    addi $zero, $zero, 0
    addi $zero, $zero, 1
    addi $zero, $zero, 2
    addi $v1, $v1, 1
    bne $v1, $v0, begin
    addi $k0, $k0, 1
    addi $k0, $k0, 2
    addi $k0, $k0, 3
    addi $k0, $k0, 4
    addi $k0, $k0, 5
    addi $k0, $k0, 6
    addi $k0, $k0, 7
    addi $k0, $k0, 8
    addi $v1, $zero, 0
    loop:
    addi $k0, $k0, 9
    addi $k0, $k0, 10
    beq $k0, $k0, next
    addi $zero, $zero, 0
    addi $zero, $zero, 0
    next:
    addi $v1, $v1, 0
    addi $v1, $v1, 0
    addi $v1, $v1, 0
    addi $v1, $v1, 1
    bne $v1, $v0, loop
    addi $zero, $zero, 13
    addi $zero, $zero, 14
    addi $zero, $zero, 15
    addi $zero, $zero, 16
    addi $zero, $zero, 17
    addi $zero, $zero, 18
    addi $zero, $zero, 19
    addi $zero, $zero, 20
    addi $zero, $zero, 21
    addi $zero, $zero, 22
    addi $zero, $zero, 23
    addi $zero, $zero, 24
    addi $zero, $zero, 25
    addi $zero, $zero, 26
    addi $zero, $zero, 27
    addi $zero, $zero, 28
    addi $zero, $zero, 29
    addi $s4, $s0, 1
    beq  $s0, $s4, fail       # 0 != 1, not taken
    addi $s1, $s0, 1          # must run -> $s1 = 1
    bne  $s0, $s0, fail       # not taken
    addi $s2, $s0, 2          # must run -> $s2 = 2
    bne  $s0, $s0, fail       # not taken
    addi $s3, $s0, 3          # must run -> $s3 = 3
    bne  $s0, $s0, fail       # not taken
    halt                    # must be reached

fail:   addi $a0, $s0, -1
    halt
