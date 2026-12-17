.text

    lui $a0, 0xCAE7
    ori $a0, $a0, 0xD5D5
    brev $a1, $a0
    ori $v0, $v0, 0xFF00
    ori $v1, $v1, 0xF0F0
    xor $k0, $v0, $v1
    xori $k1, $v0, 0xF0F0 #shouldnt signexentd
    xor $zero, $zero, $zero
    xori $zero, $zero, 0
    rotr $a2, $a0, 1
    bswp $a3, $a0
    rotr $t0, $a0, 0
    rotr $t1, $a0, 4
    rotr $t2, $a0, 8
    rotr $t3, $a0, 12
    rotr $t4, $a0, 16
    rotr $t5, $a0, 20
    rotr $t6, $a0, 24
    rotr $t7, $a0, 28

    badinstr
    halt
    .gap 0x300

    #TODO
    mfc0 $s0, $13
    mfc0 $s1, $14
    add $zero, $zero, $zero
    add $zero, $zero, $zero
    add $zero, $zero, $zero
    add $zero, $zero, $zero
    add $zero, $zero, $zero
    mtc0 $v1, $13
    mtc0 $v0, $14
    add $zero, $zero, $zero
    add $zero, $zero, $zero
    add $zero, $zero, $zero
    add $zero, $zero, $zero
    add $zero, $zero, $zero
    mfc0 $s2, $13
    mfc0 $s3, $14
    add $zero, $zero, $zero
    add $zero, $zero, $zero
    add $zero, $zero, $zero
    add $zero, $zero, $zero
    add $zero, $zero, $zero
    halt