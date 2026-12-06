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
    li a1, 0
    lw a2, size
    addi a2, a2, -1
    jal ra, quickSort

    la a0, array
    lw a1, size
    jal ra, printArray

    wfi
    li a7, 10
    ecall

quickSort:
    addi sp, sp, -16
    sw ra, 12(sp)
    sw s0, 8(sp)
    sw s1, 4(sp)
    sw s2, 0(sp)

    mv s0, a0
    mv s1, a1
    mv s2, a2

    bge s1, s2, qs_return

    jal ra, partition

    mv a0, s0
    mv a1, s1
    addi a2, v0, -1
    jal ra, quickSort

    mv a0, s0
    addi a1, v0, 1
    mv a2, s2
    jal ra, quickSort

qs_return:
    lw ra, 12(sp)
    lw s0, 8(sp)
    lw s1, 4(sp)
    lw s2, 0(sp)
    addi sp, sp, 16
    jalr x0, ra, 0

partition:
    addi sp, sp, -28
    sw ra, 24(sp)
    sw s0, 20(sp)
    sw s1, 16(sp)
    sw s2, 12(sp)
    sw s3, 8(sp)
    sw s4, 4(sp)
    sw s5, 0(sp)

    mv s0, a0
    mv s1, a1
    mv s2, a2

    slli t0, s2, 2
    add t0, s0, t0
    lw s3, 0(t0)

    addi s4, s1, -1
    mv s5, s1

part_loop:
    bge s5, s2, part_loop_end

    slli t0, s5, 2
    add t0, s0, t0
    lw t1, 0(t0)

    bge t1, s3, part_no_swap

    addi s4, s4, 1

    slli t2, s4, 2
    add t2, s0, t2
    lw t3, 0(t2)

    sw t1, 0(t2)
    sw t3, 0(t0)

part_no_swap:
    addi s5, s5, 1
    j part_loop

part_loop_end:
    addi s4, s4, 1

    slli t0, s4, 2
    add t0, s0, t0
    lw t1, 0(t0)

    slli t2, s2, 2
    add t2, s0, t2

    sw s3, 0(t0)
    sw t1, 0(t2)

    mv v0, s4

    lw ra, 24(sp)
    lw s0, 20(sp)
    lw s1, 16(sp)
    lw s2, 12(sp)
    lw s3, 8(sp)
    lw s4, 4(sp)
    lw s5, 0(sp)
    addi sp, sp, 28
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