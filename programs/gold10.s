.text
addi $s0, $zero, 10
addi $s1, $zero, 10
addi $v0, $v0, 5

#gp = bottom_mem
addi $gp, $zero, 4
sll $gp, $gp, 28

loop:
# addi $zero, $zero, 0  #uncomment to force state2
# addi $zero, $zero, 1  #uncomment to force state2
# addi $zero, $zero, 2  #uncomment to force state2
sw $s0, 0($gp)
sw $s1, 1($gp)
lw $k0, 0($gp)
lw $k1, 1($gp)
beq $k0, $k1, next
next:
addi $v1, $v1, 1
bne $v1, $v0, loop

j end

add $zero, $zero, $zero
add $zero, $zero, $zero
add $zero, $zero, $zero
add $zero, $zero, $zero
add $zero, $zero, $zero
add $zero, $zero, $zero
add $zero, $zero, $zero

end:
halt