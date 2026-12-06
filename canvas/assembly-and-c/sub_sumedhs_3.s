# Test Case: sub_sumedhs_3.s
# The overall purpose is to check if the processor can use the result of the previous instruction.
# 

.text
.globl main

main:

    addi x1, x0, 50 # x1 = 50
    addi x2, x0, 10 # x2 = 10

    # Case 1: Base. Should work always.
    # Expected: x3 should be 40.
    sub x3, x1, x2

    # Case 2: Need the value of x3. 
    # Expected: x4 should be 30 (40 - 10).
    sub x4, x3, x2

    # Case 3: Need the value of x4.
    # Expected: x5 should be 20 (30 - 10).
    sub x5, x4, x2

end:
    wfi
    j end