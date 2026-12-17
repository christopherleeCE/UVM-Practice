.text
addi $t8, $zero, 0x17
sub $t9, $zero, $t8
addi $k0, $zero, 0x8
sub $k1, $zero, $k0
# $t8: 0x17	  
# $t9: -0x17
# $k0: 0x8
# $k1: -0x8
sltu $t0, $k0, $t8 #1
sltu $t1, $t8, $k0 #0
sltu $t2, $k1, $t9 #0
sltu $t3, $t9, $k1 #1
sltu $t4, $k1, $t8 #0
sltu $t5, $t8, $k1 #1
sltu $t6, $t8, $t8 #0
sltu $t7, $zero, $zero #0
sltiu $s0, $k0, 0x17 #1
sltiu $s1, $t8, 0x8 #0
sltiu $s2, $k1, -0x17 #0
sltiu $s3, $t9, -0x8 #1
sltiu $s4, $k1, 0x17 #0
sltiu $s5, $t8, -0x8 #1
sltiu $s6, $t8, 0x17 #0
sltiu $s7, $zero, 0x0 #0
halt