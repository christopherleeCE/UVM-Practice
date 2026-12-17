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
nor $t0, $a1, $a3
nor $t1, $a0, $v0
or $t2, $v0, $zero
or $t3, $a3, $a1
or $t4, $v0, $zero
ori $t5, $a3, 0x39
ori $t6, $zero, 0x0
ori $t7, $zero, 0xFFFF
sub $s0, $a1, $a0
sub $s1, $a0, $a1
sub $s2, $zero, $v0
subu $s3, $a1, $a0
subu $s4, $a0, $a1
subu $s5, $zero, $v0
sll $s6, $v0, 17
sll $s7, $v0, 31
sll $t8, $zero, 5
srl $t9, $v0, 17
srl $k0, $v0, 31
srl $k1, $zero, 5
sra $gp, $v0, 17
sra $sp, $v0, 31
sra $fp, $zero, 5
halt