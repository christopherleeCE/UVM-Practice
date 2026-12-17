.text
add $zero, $zero, $zero
add $zero, $zero, $zero
add $zero, $zero, $zero
j pre_begin #jmp forwards
halt
.gap 0x80

sub_back:
addi $s2, $s2, 0x12
jr $ra #jreg forwards

begin:
addi $s1, $s1, 0x11
jal sub_back #jal backwards
addi $s3, $s3, 0x13
addi $s4, $s4, 0x14
jal sub_forward #jal forwards
addi $s6, $s6, 0x16
addi $s7, $s7, 0x17
add $ra, $zero, $zero
halt

pre_begin:
addi $s0, $s0, 0x10
j begin #jmp backwards
halt

sub_forward:
addi $s5, $s5, 0x15
jr $ra #jreg backwards
