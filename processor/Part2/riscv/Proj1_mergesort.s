
.data
A:    .word 4, 2, 3, 1    
temp: .space 16             
B:    .word 0, 0, 0, 0    
n:    .word 4              

.text
.globl _start

_start:

    li sp, 0x7FFFFFFC

    la s0, A          # s0 = src = base of A
    la s1, temp       # s1 = dest = base of temp
    lw s3, n          # s3 = n (4)
    li s2, 1          # s2 = size = 1


outer_loop:
    bge s2, s3, sort_done  # if (size >= n), we are done.

    li s4, 0          # s4 = left_start = 0


inner_loop:
    bge s4, s3, end_inner_loop # if (left_start >= n), this pass is done.


    add t0, s4, s2    # t0 = mid = left_start + size
    

    slli t1, s2, 1
    add t1, s4, t1    # t1 = right_end
    

    blt t1, s3, continue_merge # if (right_end < n), use it
    mv t1, s3          # else, right_end = n
    
continue_merge:

    # if (mid >= n), there's only one run left to copy.
    bge t0, s3, copy_single_run

  
    addi sp, sp, -24
    sw ra, 0(sp)
    sw s0, 4(sp)
    sw s1, 8(sp)
    sw s2, 12(sp)
    sw s3, 16(sp)
    sw s4, 20(sp)

    
    mv a0, s0         # arg 0: src array
    mv a1, s1         # arg 1: dest array
    mv a2, s4         # arg 2: left_start
    mv a3, t0         # arg 3: mid
    mv a4, t1         # arg 4: right_end
    
    jal merge         # Call the merge function


    lw ra, 0(sp)
    lw s0, 4(sp)
    lw s1, 8(sp)
    lw s2, 12(sp)
    lw s3, 16(sp)
    lw s4, 20(sp)
    addi sp, sp, 24

    j continue_inner_loop # Jump to the next merge


copy_single_run:
    mv t2, s4         # t2 = i = left_start
copy_run_loop:
    bge t2, s3, continue_inner_loop # Loop from i=left_start to n
    
    # Load from src[i]
    slli t3, t2, 2
    add t4, s0, t3    # &src[i]
    lw t5, 0(t4)
    
    # Store to dest[i]
    add t6, s1, t3    # &dest[i]
    sw t5, 0(t6)
    
    addi t2, t2, 1    # i++
    j copy_run_loop

continue_inner_loop:
    # left_start += 2 * size
    slli t0, s2, 1
    add s4, s4, t0
    j inner_loop

end_inner_loop:
  
    mv t0, s0
    mv s0, s1
    mv s1, t0
    

    slli s2, s2, 1
    j outer_loop


merge:
   
    addi sp, sp, -32
    sw ra, 0(sp)
    sw s0, 4(sp)
    sw s1, 8(sp)
    sw s2, 12(sp)
    sw s3, 16(sp)
    sw s4, 20(sp)
    sw s5, 24(sp)
    sw s6, 28(sp)


    mv s5, a2         # s5 = i = left_start
    mv s6, a3         # s6 = j = mid
    mv s0, a2         # s0 = k = left_start 
    mv s1, a3         # s1 = left_end = mid
    mv s2, a4         # s2 = right_end
    mv s3, a0         # s3 = src_base
    mv s4, a1         # s4 = dest_base

merge_loop_body:
    bge s5, s1, merge_copy_right # if (i >= left_end), left half exhausted
    bge s6, s2, merge_copy_left  # if (j >= right_end), right half exhausted

    # Load val_i = src[i]
    slli t0, s5, 2
    add t0, s3, t0    # &src[i]
    lw t1, 0(t0)      # val_i

    # Load val_j = src[j]
    slli t2, s6, 2
    add t2, s3, t2    # &src[j]
    lw t3, 0(t2)      # val_j

    # if (val_i <= val_j)
    ble t1, t3, merge_copy_left_val

    # Else (val_j < val_i), copy val_j
    slli t4, s0, 2
    add t4, s4, t4    # &dest[k]
    sw t3, 0(t4)
    addi s6, s6, 1    # j++
    addi s0, s0, 1    # k++
    j merge_loop_body

merge_copy_left_val:
    # Copy val_i
    slli t4, s0, 2
    add t4, s4, t4    # &dest[k]
    sw t1, 0(t4)
    addi s5, s5, 1    # i++
    addi s0, s0, 1    # k++
    j merge_loop_body


merge_copy_right:
    bge s6, s2, merge_done # if (j >= right_end), done
    # Load src[j]
    slli t2, s6, 2
    add t2, s3, t2
    lw t3, 0(t2)
    # Store dest[k]
    slli t4, s0, 2
    add t4, s4, t4
    sw t3, 0(t4)
    addi s6, s6, 1    # j++
    addi s0, s0, 1    # k++
    j merge_copy_right


merge_copy_left:
    bge s5, s1, merge_done # if (i >= left_end), done
    # Load src[i]
    slli t0, s5, 2
    add t0, s3, t0
    lw t1, 0(t0)
    # Store dest[k]
    slli t4, s0, 2
    add t4, s4, t4
    sw t1, 0(t4)
    addi s5, s5, 1    # i++
    addi s0, s0, 1    # k++
    j merge_copy_left

merge_done:

    # Restore all 8 registers
    lw ra, 0(sp)
    lw s0, 4(sp)
    lw s1, 8(sp)
    lw s2, 12(sp)
    lw s3, 16(sp)
    lw s4, 20(sp)
    lw s5, 24(sp)
    lw s6, 28(sp)
    addi sp, sp, 32
    ret # Return to caller


sort_done:

    la s1, B          # s1 = final_dest = B
    li s2, 0          # s2 = i = 0

copy_to_B_loop:
    bge s2, s3, done  # Loop from i=0 to n-1
    # Load from src[i]
    slli t0, s2, 2
    add t1, s0, t0    # &src[i]
    lw t2, 0(t1)
    # Store in B[i]
    add t3, s1, t0    # &B[i]
    sw t2, 0(t3)
    addi s2, s2, 1    # i++
    j copy_to_B_loop

done:
    wfi 

