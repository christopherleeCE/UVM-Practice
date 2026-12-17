.text
addi $v0, $zero, 0xFFFF
addi $v1, $zero, 0x5
addi $a0, $zero, 0x27
addi $a1, $zero, 0x39
addi $a2, $zero, 0xFFF
sll $a2, $a2, 4
addi $a2, $a2, 0xF
addi $a3, $zero, 0xFFFF
sll $a3, $a3, 16
#$zero:00000000    $at:00000000    $v0:ffffffff    $v1:00000005
#  $a0:00000027    $a1:00000039    $a2:0000ffff    $a3:ffff0000
add $t0, $v0, $v1
add $t1, $v1, $v0
add $t2, $a0, $a1
add $t3, $a1, $a0
addu $t4, $v0, $v1
addu $t5, $v1, $v0
addu $t6, $a0, $a1
addu $t7, $a1, $a0
addi $s0, $v0, 0x5
addi $s1, $v1, 0xFFFF
addi $s2, $a0, 0x39
addi $s3, $a1, 0x27
addiu $s4, $v0, 0x5
addiu $s5, $v1, 0xFFFF
addiu $s6, $a0, 0x39
addiu $s7, $a1, 0x27
and $t8, $v0, $a2
and $t9, $a2, $v0
and $k0, $v0, $a3
and $k1, $a3, $v0
andi $gp, $zero, 0xFFFF
andi $sp, $v0, 0xFFFF
andi $fp, $a2, 0xFFFF
andi $ra, $a3, 0xFFFF
halt