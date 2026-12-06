# Corrected grendel.s for Software Scheduled Pipeline (Version 7)
# - Fixed multiple hazards in 'telling' function (lasw->sw, ALU->ALU)
# - Maintained all previous fixes

.data
res:
	.word -1-1-1-1
nodes:
        .byte   97 # a
        .byte   98 # b
        .byte   99 # c
        .byte   100 # d
adjacencymatrix:
        .word   6
        .word   0
        .word   0
        .word   3
visited:
	.byte 0 0 0 0
res_idx:
        .word   3
.text
    # Manual expansion of li sp, 0x10011000
    lui  sp, 0x10011        # sp = 0x10011000
    nop
    nop
    nop
    addi sp, sp, 0
    
    li   fp, 0
    lasw ra, pump
    j    main
    nop                     # Branch Delay Slot
pump:
    j end
    nop                     # Branch Delay Slot
    ebreak

main:
    addi sp,    sp, -40
    nop
    nop
    nop                     # 3 NOPs for SP
    sw   ra, 36(sp)
    sw   fp, 32(sp)
    add  fp,    sp, x0
    nop
    nop
    nop                     # 3 NOPs for FP
    sw   x0, 24(sp)
    j    main_loop_control
    nop                     # Branch Delay Slot

main_loop_body:
    lw   t4, 24(fp)
    lasw ra,    trucks
    j    is_visited
    nop                     # Branch Delay Slot
trucks:
    xori t2,    t2, 1
    nop
    nop
    nop
    andi t2,    t2, 0xff
    nop
    nop
    nop
    beq  t2,    x0, kick
    nop                     # Branch Delay Slot

    lw   t4, 24(fp)
    lasw ra,    billowy
    j    topsort
    nop                     # Branch Delay Slot
billowy:

kick:
    lw   t2, 24(fp)
    nop
    nop
    nop
    addi t2,    t2, 1
    nop
    nop
    nop
    sw   t2, 24(fp)
main_loop_control:
    lw   t2, 24(fp)
    nop
    nop
    nop
    slti t2,    t2, 4
    nop
    nop
    nop
    beq  t2,    x0, hew
    nop                     # Branch Delay Slot
    j    main_loop_body
    nop                     # Branch Delay Slot
hew:
    sw   x0, 28(fp)
    j    welcome
    nop                     # Branch Delay Slot

wave:
    lw   t2, 28(fp)
    nop
    nop
    nop
    addi t2,    t2, 1
    nop
    nop
    nop
    sw   t2, 28(fp)
welcome:
    lw   t2, 28(fp)
    nop
    nop
    nop
    slti t2,    t2, 4
    nop
    nop
    nop
    xori t2,    t2, 1
    nop
    nop
    nop
    beq  t2,    x0, wave
    nop                     # Branch Delay Slot

    mv   t2,    x0
    mv   sp,    fp
    nop
    nop
    nop
    lw   ra, 36(sp)
    lw   fp, 32(sp)
    addi sp, sp, 40
    nop
    nop
    nop
    jr   ra
    nop                     # Branch Delay Slot
        
interest:
    lw   t4, 24(fp)
    lasw ra,    new
    j    is_visited
    nop                     # Branch Delay Slot
new:
    xori t2,    t2, 1
    nop
    nop
    nop
    andi t2,    t2, 0x0ff
    nop
    nop
    nop
    beq  t2,    x0, tasteful
    nop                     # Branch Delay Slot

    lw   t4, 24(fp)
    lasw ra,    partner
    j    topsort
    nop                     # Branch Delay Slot
partner:

tasteful:
    addi t2,    fp, 28
    nop
    nop
    nop
    mv   t4,    t2
    lasw ra,    badge
    j    next_edge
    nop                     # Branch Delay Slot
badge:
    sw   t2, 24(fp)
        
turkey:
    lw   t3, 24(fp)
    li   t2, -1
    nop
    nop
    nop
    beq  t3,    t2, telling
    nop                     # Branch Delay Slot
    j    interest
    nop                     # Branch Delay Slot
telling:
    lasw t2,    res_idx
    nop
    nop
    nop
    lw   t2,  0(t2)
    nop
    nop
    nop
    addi t4,    t2, -1
    lasw t3,    res_idx
    # FIX 1: NOPs for lasw t3 -> sw t4, 0(t3)
    nop
    nop
    nop
    sw   t4,  0(t3)
    lasw t4,    res
    
    slli t3,    t2, 2
    nop
    nop
    nop
    srli t3,    t3, 1
    nop
    nop
    nop
    srai t3,    t3, 1
    nop
    nop
    nop
    slli t3,    t3, 2
       
    xor  t6,    ra, t2
    or   t6,    ra, t2
    # FIX 2: NOPs for or t6 -> neg t6
    nop
    nop
    nop
    neg  t6,    t6
        
    lasw t2,    res
    
    # Manual expansion of li a1, 0x0000ffff
    lui  a1, 16             
    nop
    nop
    nop
    addi a1, a1, -1         
    nop
    nop
    nop
    
    and  t6,    t2, a1
    # FIX 3: NOPs for and t6 -> add t2, t4, t6
    nop
    nop
    nop
    add  t2,    t4, t6
    # FIX 4: NOPs for add t2 -> add t2, t3, t2
    nop
    nop
    nop
    add  t2,    t3, t2
    # FIX 5: NOPs for add t2 -> sw t3, 0(t2)
    nop
    nop
    nop
    lw   t3, 48(fp)
    # FIX 6: NOPs for lw t3 -> sw t3
    nop
    nop
    nop
    sw   t3,  0(t2)
    mv   sp,    fp
    nop
    nop
    nop
    lw   ra, 44(sp)
    lw   fp, 40(sp)
    addi sp,    sp, 48
    nop
    nop
    nop
    jr   ra
    nop                     # Branch Delay Slot
   
topsort:
    addi sp,    sp, -48
    nop
    nop
    nop
    sw   ra, 44(sp)
    sw   fp, 40(sp)
    mv   fp,    sp
    nop
    nop
    nop
    sw   t4, 48(fp)
    lw   t4, 48(fp)
    lasw ra,    verse
    j    mark_visited
    nop                     # Branch Delay Slot
verse:
    addi t2,    fp, 28
    lw   t5, 48(fp)
    nop
    nop
    nop
    mv   t4,    t2
    lasw ra,    joyous
    j    iterate_edges
    nop                     # Branch Delay Slot
joyous:
    addi t2,    fp, 28
    nop
    nop
    nop
    mv   t4,    t2
    lasw ra,    whispering
    j    next_edge
    nop                     # Branch Delay Slot
whispering:
    sw   t2, 24(fp)
    j    turkey
    nop                     # Branch Delay Slot

iterate_edges:
    addi sp,    sp, -24
    nop
    nop
    nop
    sw   fp, 20(sp)
    mv   fp,    sp
    nop
    nop
    nop
    sub  t6,    fp, sp
    sw   t4, 24(fp)
    sw   t5, 28(fp)
    lw   t2, 28(fp)
    nop
    nop
    nop
    sw   t2,  8(fp)
    sw   x0, 12(fp)
    lw   t2, 24(fp)
    lw   t4,  8(fp)
    lw   t3, 12(fp)
    nop
    nop
    nop
    sw   t4,  0(t2)
    sw   t3,  4(t2)
    lw   t2, 24(fp)
    mv   sp,    fp
    nop
    nop
    nop
    lw   fp, 20(sp)
    addi sp,    sp, 24
    nop
    nop
    nop
    jr   ra
    nop                     # Branch Delay Slot
        
next_edge:
    addi sp,    sp, -32
    nop
    nop
    nop
    sw   ra, 28(sp)
    sw   fp, 24(sp)
    add  fp,    x0, sp
    nop
    nop
    nop
    sw   t4, 32(fp)
    j    waggish
    nop                     # Branch Delay Slot

snail:
    lw   t2, 32(fp)
    nop
    nop
    nop
    lw   t3,  0(t2)
    lw   t2, 32(fp)
    nop
    nop
    nop
    lw   t2,  4(t2)
    nop
    nop
    nop
    mv   t5,    t2
    mv   t4,    t3
    lasw ra,    induce
    j    has_edge
    nop                     # Branch Delay Slot
induce:
    beq  t2,    x0, quarter
    nop                     # Branch Delay Slot
    lw   t2, 32(fp)
    nop
    nop
    nop
    lw   t2,  4(t2)
    nop
    nop
    nop
    addi t4,    t2, 1
    lw   t3, 32(fp)
    nop
    nop
    nop
    sw   t4,  4(t3)
    j    cynical
    nop                     # Branch Delay Slot

quarter:
    lw   t2, 32(fp)
    nop
    nop
    nop
    lw   t2,  4(t2)
    nop
    nop
    nop
    addi t3,    t2, 1
    lw   t2, 32(fp)
    nop
    nop
    nop
    sw   t3,  4(t2)

waggish:
    lw   t2, 32(fp)
    nop
    nop
    nop
    lw   t2,  4(t2)
    nop
    nop
    nop
    slti t2,    t2, 4
    nop
    nop
    nop
    beq  t2,    x0, mark
    nop                     # Branch Delay Slot
    j    snail
    nop                     # Branch Delay Slot
mark:
    li   t2, -1

cynical:
    mv   sp,    fp
    nop
    nop
    nop
    lw   ra, 28(sp)
    lw   fp, 24(sp)
    addi sp,    sp, 32
    nop
    nop
    nop
    jr   ra
    nop                     # Branch Delay Slot
has_edge:
    addi sp,    sp, -32
    nop
    nop
    nop
    sw   fp, 28(sp)
    mv   fp,    sp
    nop
    nop
    nop
    sw   t4, 32(fp)
    sw   t5, 36(fp)
    lasw t2,    adjacencymatrix
    lw   t3, 32(fp)
    nop
    nop
    nop
    slli t3,    t3, 2
    nop
    nop
    nop
    add  t2,    t3, t2
    nop
    nop
    nop
    lw   t2,  0(t2)
    # FIX: NOPs for lw t2 -> sw t2
    nop
    nop
    nop
    sw   t2, 16(fp)
    
    li   t2,  1
    # FIX: NOPs for li t2 -> sw t2
    nop
    nop
    nop
    sw   t2,  8(fp)
    sw   x0, 12(fp)
    j    measley
    nop                     # Branch Delay Slot

look:
    lw   t2,  8(fp)
    nop
    nop
    nop
    slli t2,    t2, 1
    # FIX: NOPs for slli t2 -> sw t2
    nop
    nop
    nop
    sw   t2,  8(fp)
    
    lw   t2, 12(fp)
    nop
    nop
    nop
    addi t2,    t2, 1
    # FIX: NOPs for addi t2 -> sw t2
    nop
    nop
    nop
    sw   t2, 12(fp)
measley:
    lw   t3, 12(fp)
    lw   t2, 36(fp)
    nop
    nop
    nop
    slt  t2,    t3, t2
    nop
    nop
    nop
    beq  t2,    x0, experience
    nop                     # Branch Delay Slot
    j    look
    nop                     # Branch Delay Slot
experience:
    lw   t3,  8(fp)
    lw   t2, 16(fp)
    nop
    nop
    nop
    and  t2,    t3, t2
    nop
    nop
    nop
    slt  t2,    x0, t2
    nop
    nop
    nop
    andi t2,    t2, 0xff
    mv   sp,    fp
    nop
    nop
    nop
    lw   fp, 28(sp)
    addi sp,    sp, 32
    nop
    nop
    nop
    jr   ra
    nop                     # Branch Delay Slot
        
mark_visited:
    addi sp,    sp, -32
    nop
    nop
    nop
    sw   fp, 28(sp)
    mv   fp,    sp
    nop
    nop
    nop
    sw   t4, 32(fp)
    li   t2,  1
    # FIX: NOPs for li t2 -> sw t2
    nop
    nop
    nop
    sw   t2,  8(fp)
    sw   x0, 12(fp)
    j    recast
    nop                     # Branch Delay Slot

example:
    lw   t2,  8(fp)
    nop
    nop
    nop
    slli t2,    t2, 8
    # FIX: NOPs for slli t2 -> sw t2
    nop
    nop
    nop
    sw   t2,  8(fp)
    
    lw   t2, 12(fp)
    nop
    nop
    nop
    addi t2,    t2, 1
    # FIX: NOPs for addi t2 -> sw t2
    nop
    nop
    nop
    sw   t2, 12(fp)
recast:
    lw   t3, 12(fp)
    lw   t2, 32(fp)
    nop
    nop
    nop
    slt  t2,    t3, t2
    nop
    nop
    nop
    beq  t2,    x0, pat
    nop                     # Branch Delay Slot
    j    example
    nop                     # Branch Delay Slot
pat:
    lasw t2, visited
    # FIX: NOPs for lasw t2 -> sw t2
    nop
    nop
    nop
    sw   t2, 16(fp)
    
    lw   t2, 16(fp)
    nop
    nop
    nop
    lw   t3,  0(t2)
    lw   t2,  8(fp)
    nop
    nop
    nop
    or   t3,    t3, t2
    nop
    nop
    nop
    lw   t2, 16(fp)
    nop
    nop
    nop
    sw   t3,  0(t2)
    mv   sp,    fp
    nop
    nop
    nop
    lw   fp, 28(sp)
    addi sp,    sp, 32
    nop
    nop
    nop
    jr   ra
    nop                     # Branch Delay Slot
        
is_visited:
    addi sp,    sp, -32
    nop
    nop
    nop
    sw   fp, 28(sp)
    mv   fp,    sp
    nop
    nop
    nop
    sw   t4, 32(fp)
    ori  t2,    x0, 1
    # FIX: NOPs for ori t2 -> sw t2
    nop
    nop
    nop
    sw   t2,  8(fp)
    sw   x0, 12(fp)
    j    evasive
    nop                     # Branch Delay Slot

justify:
    lw   t2,  8(fp)
    nop
    nop
    nop
    slli t2,    t2, 8
    # FIX: NOPs for slli t2 -> sw t2
    nop
    nop
    nop
    sw   t2,  8(fp)
    
    lw   t2, 12(fp)
    nop
    nop
    nop
    addi t2,    t2, 1
    # FIX: NOPs for addi t2 -> sw t2
    nop
    nop
    nop
    sw   t2, 12(fp)
evasive:
    lw   t3, 12(fp)
    lw   t2, 32(fp)
    nop
    nop
    nop
    slt  t2,    t3, t2
    nop
    nop
    nop
    beq  t2,    x0, representative
    nop                     # Branch Delay Slot
    j    justify
    nop                     # Branch Delay Slot
representative:
    lasw t2,    visited
    # FIX: NOPs for lasw t2 -> lw t2
    nop
    nop
    nop
    lw   t2,  0(t2)
    
    # FIX: NOPs for lw t2 -> sw t2
    nop
    nop
    nop
    sw   t2, 16(fp)
    
    lw   t3, 16(fp)
    lw   t2,  8(fp)
    nop
    nop
    nop
    and  t2,    t3, t2
    nop
    nop
    nop
    slt  t2,    x0, t2
    nop
    nop
    nop
    andi t2,    t2, 0xff
    mv   sp,    fp
    nop
    nop
    nop
    lw   fp, 28(sp)
    addi sp,    sp, 32
    nop
    nop
    nop
    jr   ra
    nop                     # Branch Delay Slot

end:
    wfi
