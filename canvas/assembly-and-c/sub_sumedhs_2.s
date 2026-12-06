# Test Case: sub_sumedhs_2.s
#

.text
.globl main

main:

    lui x1, 0x80000  # Load 0x80000000 to x1
    addi x1, x1, -1  # x1 now 0x7FFFFFFF

    # x2 = -1 (0xFFFFFFFF)
    addi x2, x0, -1

    lui x3, 0x80000

    # x4 = 1
    addi x4, x0, 1


    # Case 1: 0x7FFFFFFF - (-1) == 0x7FFFFFFF + 1, which wraps around to 0x80000000.
    # Purpose: Subtracting a negative number is equivalent to adding a positive.
    # Expected: x5 = 0x80000000 
    sub x5, x1, x2


    # Case 2: 0x80000000 - 1 should wrap around to 0x7FFFFFFF.
    # Purpose: Subtracting a positive from the most negative number.
    # Expected: x6 = 0x7FFFFFFF 
    sub x6, x3, x4

end:

    wfi
    j end