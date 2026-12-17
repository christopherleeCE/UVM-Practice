.text
addi $t8, $zero, 0x17
sub $t9, $zero, $t8
addi $k0, $zero, 0x8
sub $k1, $zero, $k0
# $t8: 0x17	  
# $t9: -0x17
# $k0: 0x8
# $k1: -0x8
slt $t0, $k0, $t8 #1
slt $t1, $t8, $k0 #0
slt $t2, $k1, $t9 #0
slt $t3, $t9, $k1 #1
slt $t4, $k1, $t8 #1
slt $t5, $t8, $k1 #0
slt $t6, $t8, $t8 #0
slt $t7, $zero, $zero #0
slti $s0, $k0, 0x17 #1
slti $s1, $t8, 0x8 #0
slti $s2, $k1, -0x17 #0
slti $s3, $t9, -0x8 #1
slti $s4, $k1, 0x17 #1
slti $s5, $t8, -0x8 #0
slti $s6, $t8, 0x17 #0
slti $s7, $zero, 0x0 #0
halt