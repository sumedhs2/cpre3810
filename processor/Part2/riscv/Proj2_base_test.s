.data
.align 2
mem_test_val: .word 0xDEADBEEF  
mem_dest_val: .word 0x00000000  

.text
.global _start

_start:
    # Initialize Registers
    addi x5, zero, 10          # x5 = 10
    addi x6, zero, 3           # x6 = 3
    addi x7, zero, -5          # x7 = -5
    nop
    nop
    nop                        # 3 NOPs before using registers

    # Arithmetic (R-Type) 
    add  x5, x5, x6            # x5 = 13
    nop
    nop
    nop                        # Wait for x5
    sub  x6, x5, x7            # x6 = 18
    nop
    nop
    nop                        # Wait for x6
    slt  x7, x7, x6            # x7 = 1
    nop
    nop
    nop                        # Wait for x7

    # Arithmetic (I-Type) 
    addi x5, x5, 100           # x5 = 113
    nop
    nop
    nop                        # Wait for x5
    slti x6, x6, 10            # x6 = 0
    nop
    nop
    nop

    # Logical (R-Type)
    addi x8, zero, 0xF0        # x8 = 0xF0
    addi x9, zero, 0x0F        # x9 = 0x0F
    nop
    nop
    nop

    and  x10, x8, x9           # x10 = 0x00
    or   x11, x8, x9           # x11 = 0xFF
    nop
    nop
    nop
    xor  x12, x11, x9          # x12 = 0xF0
    nop
    nop
    nop

    # Shifts
    slli x14, x11, 4           # x14 = 0xFF0
    nop
    nop
    nop

    # Memory Operations 
    # REPLACED 'la' with Manual LUI + NOPs to avoid hidden hazards
    
    # 1. Load address of mem_test_val (0x10010000) into x23
    lui  x23, 0x10010          # x23 = 0x10010000
    nop
    nop
    nop                        # Wait for lui write
    
    # 2. Load address of mem_dest_val (0x10010004) into x24
    lui  x24, 0x10010          # x24 = 0x10010000
    nop
    nop
    nop                        # Wait for lui write
    addi x24, x24, 4           # x24 = 0x10010004
    nop
    nop
    nop                        # Wait for addi write

    # 3. Perform Load
    lw   x25, 0(x23)           # x25 = 0xDEADBEEF
    nop
    nop
    nop                        # Wait for Load Result
    
    # 4. Perform Add
    addi x26, x25, 1           # x26 = 0xDEADBEF0
    nop
    nop
    nop                        # Wait for addi result
    
    # 5. Perform Store
    sw   x26, 0(x24)           # Store 0xDEADBEF0

done:
   wfi
