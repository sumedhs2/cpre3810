.data
array: .word 8, 2, 7, 3, 5, 4, 1, 6
size:  .word 8
space: .asciz " "
newline: .asciz "\n"

.text
.globl main
main:
    la a0, array
    lw a1, size
    jal ra, printArray

    la a0, array
    lw a1, size
    jal ra, selectionSort

    la a0, array
    lw a1, size
    jal ra, printArray

    wfi
    li a7, 10
    ecall

selectionSort:
    mv s0, a0
    mv s1, a1
    li s2, 0
sel_outer_loop:
    addi t0, s1, -1
    bge s2, t0, sel_sort_end
    mv s4, s2
    addi s3, s2, 1
sel_inner_loop:
    bge s3, s1, sel_inner_end

    slli t1, s4, 2
    add t1, s0, t1
    lw t2, 0(t1)

    slli t3, s3, 2
    add t3, s0, t3
    lw t4, 0(t3)

    bge t2, t4, sel_no_new_min
    j sel_new_min
sel_new_min:
    mv s4, s3
sel_no_new_min:
    addi s3, s3, 1
    j sel_inner_loop
sel_inner_end:
    slli t0, s2, 2
    add t0, s0, t0
    lw t1, 0(t0)

    slli t2, s4, 2
    add t2, s0, t2
    lw t3, 0(t2)

    sw t3, 0(t0)
    sw t1, 0(t2)

    addi s2, s2, 1
    j sel_outer_loop
sel_sort_end:
    jalr x0, ra, 0

printArray:
    mv s0, a0
    mv s1, a1
    li s2, 0
print_loop:
    bge s2, s1, print_end
    slli t0, s2, 2
    add t1, s0, t0
    lw a0, 0(t1)
    li a7, 1
    ecall

    la a0, space
    li a7, 4
    ecall

    addi s2, s2, 1
    j print_loop
print_end:
    la a0, newline
    li a7, 4
    ecall
    jalr x0, ra, 0