.data
A:    .word 4, 2, 3, 1    
temp: .space 16             
B:    .word 0, 0, 0, 0    
n:    .word 4              

.text
.globl _start

_start:
    # Manual expansion of li sp, 0x7FFFFFFC
    lui sp, 0x80000   
    nop
    nop
    nop
    addi sp, sp, -4   
    
    nop
    nop
    nop               

    # Manual expansion: la s0, A
    lui s0, 0x10010
    nop
    nop
    nop
    addi s0, s0, 0    
    
    # Manual expansion: la s1, temp
    lui s1, 0x10010
    nop
    nop
    nop
    addi s1, s1, 16   

    # Manual expansion: lw s3, n
    lui s3, 0x10010
    nop
    nop
    nop
    addi s3, s3, 48   
    nop
    nop
    nop
    lw s3, 0(s3)      
    
    li s2, 1          
    nop
    nop
    nop               

outer_loop:
    bge s2, s3, sort_done
    nop               # Branch Delay Slot

    li s4, 0          
    nop
    nop
    nop               

inner_loop:
    bge s4, s3, end_inner_loop
    nop               # Branch Delay Slot

    add t0, s4, s2    # t0 = mid
    slli t1, s2, 1    # t1 = size * 2
    nop
    nop
    nop               
    add t1, s4, t1    # t1 = right_end
    nop
    nop
    nop               

    blt t1, s3, continue_merge
    nop               # Branch Delay Slot
    
    mv t1, s3         
    nop
    nop
    nop               

continue_merge:
    bge t0, s3, copy_single_run
    nop               # Branch Delay Slot

    # Setup Stack
    addi sp, sp, -24
    nop
    nop
    nop               
    sw ra, 0(sp)
    sw s0, 4(sp)
    sw s1, 8(sp)
    sw s2, 12(sp)
    sw s3, 16(sp)
    sw s4, 20(sp)

    # Setup Arguments
    mv a0, s0
    mv a1, s1
    mv a2, s4
    mv a3, t0
    mv a4, t1
    nop
    nop
    nop               

    jal merge         
    nop               # Branch Delay Slot

    # Restore Stack
    lw ra, 0(sp)
    lw s0, 4(sp)
    lw s1, 8(sp)
    lw s2, 12(sp)
    lw s3, 16(sp)
    lw s4, 20(sp)
    addi sp, sp, 24
    nop
    nop
    nop               

    j continue_inner_loop
    nop               # Branch Delay Slot

copy_single_run:
    mv t2, s4         
    nop
    nop
    nop               

copy_run_loop:
    bge t2, s3, continue_inner_loop
    nop               # Branch Delay Slot
    
    slli t3, t2, 2
    nop
    nop
    nop               
    add t4, s0, t3    
    nop
    nop
    nop               
    lw t5, 0(t4)
    
    add t6, s1, t3    
    nop
    nop
    nop               
    sw t5, 0(t6)
    
    addi t2, t2, 1
    nop
    nop
    nop               
    j copy_run_loop
    nop               # Branch Delay Slot

continue_inner_loop:
    slli t0, s2, 1
    nop
    nop
    nop               
    add s4, s4, t0
    nop
    nop
    nop               
    j inner_loop
    nop               # Branch Delay Slot

end_inner_loop:
    # FIXED: Inserted NOPs for pointer swap hazard
    mv t0, s0
    nop
    nop
    nop
    mv s0, s1
    nop
    nop
    nop
    mv s1, t0
    
    slli s2, s2, 1
    nop
    nop
    nop               
    j outer_loop
    nop               # Branch Delay Slot


merge:
    addi sp, sp, -32
    nop
    nop
    nop               
    sw ra, 0(sp)
    sw s0, 4(sp)
    sw s1, 8(sp)
    sw s2, 12(sp)
    sw s3, 16(sp)
    sw s4, 20(sp)
    sw s5, 24(sp)
    sw s6, 28(sp)

    mv s5, a2         
    mv s6, a3         
    mv s0, a2         
    mv s1, a3         
    mv s2, a4         
    mv s3, a0         
    mv s4, a1         
    nop
    nop
    nop               

merge_loop_body:
    bge s5, s1, merge_copy_right
    nop               # Branch Delay Slot
    bge s6, s2, merge_copy_left
    nop               # Branch Delay Slot

    # Load src[i]
    slli t0, s5, 2
    nop
    nop
    nop               
    add t0, s3, t0
    nop
    nop
    nop               
    lw t1, 0(t0)      

    # Load src[j]
    slli t2, s6, 2
    nop
    nop
    nop               
    add t2, s3, t2
    nop
    nop
    nop               
    lw t3, 0(t2)      
    nop
    nop
    nop               

    # Compare
    ble t1, t3, merge_copy_left_val
    nop               # Branch Delay Slot

    # Copy val_j
    slli t4, s0, 2
    nop
    nop
    nop               
    add t4, s4, t4
    nop
    nop
    nop               
    sw t3, 0(t4)
    addi s6, s6, 1
    addi s0, s0, 1
    nop
    nop
    nop               
    j merge_loop_body
    nop               # Branch Delay Slot

merge_copy_left_val:
    slli t4, s0, 2
    nop
    nop
    nop
    add t4, s4, t4
    nop
    nop
    nop
    sw t1, 0(t4)
    addi s5, s5, 1
    addi s0, s0, 1
    nop
    nop
    nop
    j merge_loop_body
    nop               # Branch Delay Slot

merge_copy_right:
    bge s6, s2, merge_done
    nop               # Branch Delay Slot
    
    slli t2, s6, 2
    nop
    nop
    nop
    add t2, s3, t2
    nop
    nop
    nop
    lw t3, 0(t2)
    
    slli t4, s0, 2
    nop
    nop
    nop
    add t4, s4, t4
    nop
    nop
    nop               
    sw t3, 0(t4)
    
    addi s6, s6, 1
    addi s0, s0, 1
    nop
    nop
    nop
    j merge_copy_right
    nop               # Branch Delay Slot

merge_copy_left:
    bge s5, s1, merge_done
    nop               # Branch Delay Slot

    slli t0, s5, 2
    nop
    nop
    nop
    add t0, s3, t0
    nop
    nop
    nop
    lw t1, 0(t0)

    slli t4, s0, 2
    nop
    nop
    nop
    add t4, s4, t4
    nop
    nop
    nop               
    sw t1, 0(t4)

    addi s5, s5, 1
    addi s0, s0, 1
    nop
    nop
    nop
    j merge_copy_left
    nop               # Branch Delay Slot

merge_done:
    lw ra, 0(sp)
    lw s0, 4(sp)
    lw s1, 8(sp)
    lw s2, 12(sp)
    lw s3, 16(sp)
    lw s4, 20(sp)
    lw s5, 24(sp)
    lw s6, 28(sp)
    addi sp, sp, 32
    nop
    nop
    nop               
    ret
    nop               # Branch Delay Slot

sort_done:
    # Manual expansion: la s1, B
    lui s1, 0x10010
    nop
    nop
    nop
    addi s1, s1, 32   
    
    li s2, 0
    nop
    nop
    nop

copy_to_B_loop:
    bge s2, s3, done
    nop               # Branch Delay Slot

    slli t0, s2, 2
    nop
    nop
    nop
    add t1, s0, t0
    nop
    nop
    nop
    lw t2, 0(t1)

    add t3, s1, t0
    nop
    nop
    nop
    sw t2, 0(t3)

    addi s2, s2, 1
    nop
    nop
    nop
    j copy_to_B_loop
    nop               # Branch Delay Slot

done:
    wfi
