.text
add $v0, $zero, $zero #i = 0
addi $v1, $zero, 1024
addi $gp, $zero, 4
sll $gp, $gp, 28
# addi $gp, $gp, 1024 #uncomment to test addr space above valid addr's
# add $gp, $zero, $zero #uncomment to test addr space near zero
addi $k0, $k0, 0xA000
for_start:
    beq $v0, $v1, for_end #for(i < 1024)
    add $k1, $k0, $v0
    add $sp, $gp, $v0
    sw $sp, $k1, 0

    #i++, jmp for_start
    addi $v0, $v0, 1
    beq $zero, $zero, for_start
for_end:
add $zero, $zero, $zero
add $zero, $zero, $zero
add $zero, $zero, $zero
lw $a0, $gp, 0
lw $a1, $zero, 0
lw $a2, $gp, 1024
halt

