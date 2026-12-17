.text
addi $v0, $zero, 17
add $v1, $zero, $v0
addi $a0, $zero, 0xFFFF
sub $a0, $a0, $v0
add $a1, $zero, $a0
beq $zero, $zero, start
add $zero, $zero, $zero
add $zero, $zero, $zero

end:
add $zero, $zero, $zero
addi $at, $at, 0xAFE
add $zero, $zero, $zero
halt
add $zero, $zero, $zero

pre_end:
add $zero, $zero, $zero
addi $at, $zero, 0x7000
add $zero, $zero, $zero
beq $zero, $zero, end
add $zero, $zero, $zero
#$zero:00000000	  $at:00000000	  
#$v0:00000011	  $v1:00000011	  $a0:ffffffee	  $a1:ffffffee
.gap 0x90
start:
add $zero, $zero, $zero
beq $v1, $v0, jmp1
add $zero, $zero, $zero
addi $ra, $zero, 0xFFFF #incorrect, bypass
add $zero, $zero, $zero
jmp1:
addi $t1, $zero, 1 #correct
beq $zero, $v0, nojmp1
add $zero, $zero, $zero
addi $t2, $zero, 2 #correct
add $zero, $zero, $zero
beq $zero, $zero, nojmp1_bypass

nojmp1:
add $zero, $zero, $zero
addi $ra, $zero, 0xFFFF #inccorection 
add $zero, $zero, $zero

nojmp1_bypass:
add $zero, $zero, $zero
beq $a1, $a0, jmp2
add $zero, $zero, $zero
addi $ra, $zero, 0xFFFF #incorrect, bypass
add $zero, $zero, $zero

jmp2:
addi $t3, $zero, 3 #correct
beq $zero, $a0, nojmp2
add $zero, $zero, $zero
addi $t4, $zero, 4 #correct
add $zero, $zero, $zero
beq $zero, $zero, nojmp2_bypass

nojmp2:
add $zero, $zero, $zero
addi $ra, $zero, 0xFFFF #inccorection 
add $zero, $zero, $zero

nojmp2_bypass:
add $zero, $zero, $zero
bne $a1, $v0, jmp3
add $zero, $zero, $zero
addi $ra, $zero, 0xFFFF #incorrect, bypass
add $zero, $zero, $zero
jmp3:
addi $t5, $zero, 5 #correct
bne $v1, $v0, nojmp3
add $zero, $zero, $zero
addi $t6, $zero, 6 #correct
add $zero, $zero, $zero
beq $zero, $zero, nojmp3_bypass

nojmp3:
add $zero, $zero, $zero
addi $ra, $zero, 0xFFFF #inccorection 
add $zero, $zero, $zero

nojmp3_bypass:
add $zero, $zero, $zero
bne $v1, $a0, jmp4
add $zero, $zero, $zero
addi $ra, $zero, 0xFFFF #incorrect, bypass
add $zero, $zero, $zero

jmp4:
addi $t7, $zero, 7 #correct
bne $a1, $a0, nojmp4
add $zero, $zero, $zero
addi $t8, $zero, 8 #correct
add $zero, $zero, $zero
beq $zero, $zero, nojmp4_bypass

nojmp4:
add $zero, $zero, $zero
addi $ra, $zero, 0xFFFF #inccorection 
add $zero, $zero, $zero

nojmp4_bypass:
add $zero, $zero, $zero
add $zero, $zero, $zero
add $zero, $zero, $zero
bne $a0, $v0, pre_end
add $zero, $zero, $zero
add $zero, $zero, $zero
add $zero, $zero, $zero

