# Test Case: sub_sumedhs_1.s
#
# I had to use addi to setup the tests.

.text
.globl main

main:
    # Case 1: 10 - 5 = 5 
    # Purpose: Verify a simple positive subtraction. IE you not dumbass and shit works.
    # Expected: x3 = 5
    addi x1, x0, 10
    addi x2, x0, 5
    sub x3, x1, x2

    # Case 2: 7 - 12 = -5
    # Purpose: Verify a simple subtraction resulting in a negative number.
    # Expected: x6 = -5 (0xFFFFFFFB)
    addi x4, x0, 7
    addi x5, x0, 12
    sub x6, x4, x5

    # Test Case 3: 20 - 20 = 0
    # Purpose: Verify that subtracting a number from itself results in zero.
    # Expected: x8 = 0
    addi x7, x0, 20
    sub x8, x7, x7

    # Test Case 4: 15 - 0 = 15
    # Purpose: Verify that subtracting zero from a number leaves it unchanged.
    # Expected: x10 = 15
    addi x9, x0, 15
    sub x10, x9, x0 

end:
    wfi
    j end