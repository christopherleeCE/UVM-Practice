.text

    #[$a0:00000000	  $a1:0000beef	  $a2:dead0000	  $a3:deadbeef]
    add $a0, $zero, $zero
    addi $a1, $zero, 0xBEEF
    andi $a1, $a1, 0xFFFF
    addi $a2, $zero, 0XDEAD
    sll $a2, $a2, 16
    add $a3, $a1, $a2

    #gp = bottom_mem
    addi $gp, $zero, 4
    sll $gp, $gp, 28

    #same as 'a' regs
    sw $a0, 0($gp)
    sw $a1, 1($gp)
    sw $a2, 2($gp)
    sw $a3, 3($gp)

    #lower 2 bytes of 'a' regs
    sh $a0, 4($gp)
    sh $a1, 5($gp)
    sh $a2, 6($gp)
    sh $a3, 7($gp)

    #lower bytes of 'a' regs
    sb $a0, 8($gp)
    sb $a1, 9($gp)
    sb $a2, 10($gp)
    sb $a3, 11($gp)

    #same as 'a' regs
    lw $t0, 0($gp)
    lw $t1, 1($gp)
    lw $t2, 2($gp)
    lw $t3, 3($gp)

    #lower 2 bytes of 'a' regs
    lhu $t4, 4($gp)
    lhu $t5, 5($gp)
    lhu $t6, 6($gp)
    lhu $t7, 7($gp)

    #lower bytes of 'a' regs
    lbu $s0, 8($gp)
    lbu $s1, 9($gp)
    lbu $s2, 10($gp)
    lbu $s3, 11($gp)

halt
