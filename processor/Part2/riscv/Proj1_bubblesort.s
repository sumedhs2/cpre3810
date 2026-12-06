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
    jal ra, bubbleSort

    la a0, array
    lw a1, size
    jal ra, printArray

    wfi
    li a7, 10
    ecall

bubbleSort:
    mv s0, a0
    mv s1, a1
    addi s2, x0, 0
outer_loop:
    addi t0, s1, -1
    bge s2, t0, bubble_end
    addi s3, x0, 0
inner_loop:
    sub t1, s1, s2
    addi t1, t1, -1
    bge s3, t1, inner_end

    slli t2, s3, 2
    add t3, s0, t2
    lw t4, 0(t3)
    lw t5, 4(t3)

    ble t4, t5, no_swap

    sw t5, 0(t3)
    sw t4, 4(t3)
no_swap:
    addi s3, s3, 1
    j inner_loop
inner_end:
    addi s2, s2, 1
    j outer_loop
bubble_end:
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