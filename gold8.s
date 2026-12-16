.text
ori $v0, $zero, 0xBEEF
ori $v1, $zero, 0xCAFE
lui $v0, 0xFAFA
lui $v1, 0x0505
add $k0, $v0, $zero
add $k1, $v1, $zero
ori $k0, $k0, 0xBEEF
ori $k1, $k1, 0xCAFE
addi $ra, $zero, 0xFFFF
add $zero, $zero, $zero
add $zero, $zero, $zero
add $zero, $zero, $zero

    #[$a0:00000000	  $a1:0000beef	  $a2:dead0000	  $a3:deadbeef]
    ori $a0, $zero, 0x7311
    addi $a1, $zero, 0xBEEF
    andi $a1, $a1, 0xFFFF
    addi $a2, $zero, 0XDEAD
    sll $a2, $a2, 16
    add $a3, $a1, $a2

    #gp = bottom_mem
    addi $gp, $zero, 4
    sll $gp, $gp, 28
    sw $ra, 20($gp)

    #same as 'a' regs
    sw $a0, 0($gp)
    sw $a1, 1($gp)
    sw $a2, 2($gp)
    sw $a3, 3($gp)
    sw $a0, 21($gp)
    sw $a1, 22($gp)
    sw $a2, 23($gp)
    sw $a3, 24($gp)

    ll $t0, 21($gp)
    lui $t1, 0xd5d5
    or $t0, $t1, $t0
    sc $t0, 21($gp)
    add $t8, $zero, $t0 #move retval to t8, good write
    ll $t0, 22($gp)
        add $zero, $zero, $zero
        add $zero, $zero, $zero
        add $zero, $zero, $zero
    sw $k0, 22($gp)
    lui $t1, 0x900d
    or $t0, $t1, $t0
    sc $t0, 22($gp)
    add $t9, $zero, $t0 #move retval to t9, bad write
    lw $t0, 21($gp) #load the written words, from sc
    lw $t1, 22($gp) #load the written words, from sw
    # ll $t1, 1($gp)
    # ll $t2, 2($gp)
    # ll $t3, 3($gp)


add $zero, $zero, $zero
add $zero, $zero, $zero
add $zero, $zero, $zero
halt

halt