# Proj1_base_test.s
#
# Tests all basic arithmetic, logical, and shift instructions.


.data
.align 2
mem_test_val: .word 0xDEADBEEF  
mem_dest_val: .word 0x00000000  
.text
.global _start

_start:

    addi x5, zero, 10          # x5 = 10
    addi x6, zero, 3           # x6 = 3
    addi x7, zero, -5          # x7 = -5 (0xFFFFFFFB)

    # Arithmetic (R-Type) 
    add  x5, x5, x6            # x5 = 10 + 3 = 13
    sub  x6, x5, x7            # x6 = 13 - (-5) = 18
    slt  x7, x7, x6            # x7 = (-5 < 18) ? 1 : 0 = 1

    # Arithmetic (I-Type) 
    addi x5, x5, 100           # x5 = 13 + 100 = 113
    slti x6, x6, 10            # x6 = (18 < 10) ? 1 : 0 = 0

    # Logical (R-Type)
    # x5 = 113 (0x71), x6 = 0, x7 = 1
    addi x8, zero, 0xF0         # x8 = 0xF0
    addi x9, zero, 0x0F         # x9 = 0x0F
    
    and  x10, x8, x9           # x10 = 0xF0 & 0x0F = 0x00
    or   x11, x8, x9           # x11 = 0xF0 | 0x0F = 0xFF
    xor  x12, x11, x9          # x12 = 0xFF ^ 0x0F = 0xF0
  #  nor  x13, x8, x9           # x13 = ~(0xF0 | 0x0F) = ~0xFF = 0xFFFFFF00

    #  Shifts (I-Type)

    slli x14, x11, 4           # x14 = 0xFF << 4 = 0xF_F0

    srli x15, x13, 8           # x15 = 0xFFFFFF00 >> 8 (logical) = 0x00FFFFFF
    srai x16, x13, 8           # x16 = 0xFFFFFF00 >> 8 (arith) = 0xFFFFFFFF


	#  Shifts (R-Type)
	addi x17, zero, 2          # x17 = 2 (shift amount)

	

	lui  x18, 0xABCD0


	lui  x19, 0x80000

	sll  x20, x18, x17         # x20 = 0xABCD0000 << 2 = 0x2F340000
    srl  x21, x19, x17         # x21 = 0x80000000 >> 2 (logical) = 0x20000000
    sra  x22, x19, x17         # x22 = 0x80000000 >> 2 (arith) = 0xE0000000

    #  Memory Operations 
    la   x23, mem_test_val     # Load address of mem_test_val
    la   x24, mem_dest_val     # Load address of mem_dest_val
    
    lw   x25, 0(x23)           # x25 = 0xDEADBEEF
    addi x26, x25, 1           # x26 = 0xDEADBEF0
    sw   x26, 0(x24)           # Store 0xDEADBEF0 at mem_dest_val

    #  PC-relative Instructions 
    lui  x27, 0xABCDE         # x27 = 0xABCDE000
    auipc x28, 0x12345         # x28 = pc + 0x12345000


done:
   wfi    
