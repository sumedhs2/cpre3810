# Proj1_cf_test.s
#
# Tests control-flow instructions (branches and jumps) with a
# nested call depth of 5.
#
# Call chain: _start -> func1 -> func2 -> func3 -> func4
#
# Each function saves/restores 'ra' and 's0' to test stack management.
# Each function also tests a set of branch instructions.

.text
.global _start

_start:
    # Set up stack pointer at a high address
    # In a real system, this would be set by the bootloader.
    lui  sp, 0x10000
    
    # Pass 10 in a0, 5 in a1
    addi a0, zero, 10
    addi a1, zero, 5

    # Call depth 1 -> 2
    jal  ra, func1
    
    # Final result will be in a0.
    # Expected: (10 + 5) * 2 = 30
    
done:
    beq  zero, zero, done      # Infinite loop

# --- Function 1: Tests BEQ ---
# a0 = 10, a1 = 5
func1:
    # --- Stack Frame (Prologue) ---
    addi sp, sp, -8           # Allocate 8 bytes (for ra, s0)
    sw   ra, 4(sp)            # Save return address
    sw   s0, 0(sp)            # Save callee-saved register s0

    # --- Body ---
    add  s0, a0, a1           # s0 = 10 + 5 = 15
    beq  a1, zero, f1_skip    # Branch (not taken)
    add  s0, s0, zero         # Delay slot (or just normal instr)
f1_skip:
    beq  zero, zero, f1_cont  # Branch (always taken)
    add  s0, s0, s0           # This should be skipped
f1_cont:
    
    mov  a0, s0               # Pass result (15) to func2
    
    # Call depth 2 -> 3
    jal  ra, func2

    # --- Stack Frame (Epilogue) ---
    lw   s0, 0(sp)            # Restore s0
    lw   ra, 4(sp)            # Restore ra
    addi sp, sp, 8            # Deallocate stack frame
    
    jalr zero, 0(ra)          # Return to _start

# --- Function 2: Tests BNE ---
# a0 = 15
func2:
    # --- Stack Frame (Prologue) ---
    addi sp, sp, -8
    sw   ra, 4(sp)
    sw   s0, 0(sp)

    # --- Body ---
    mov  s0, a0               # s0 = 15
    addi t0, zero, 15
    
    bne  s0, t0, f2_skip      # Branch (not taken) s0 == t0
    add  s0, s0, zero
f2_skip:
    bne  s0, zero, f2_cont    # Branch (taken) s0 != 0
    add  s0, s0, s0           # This should be skipped
f2_cont:
    
    mov  a0, s0               # Pass result (15) to func3
    
    # Call depth 3 -> 4
    jal  ra, func3

    # --- Stack Frame (Epilogue) ---
    lw   s0, 0(sp)
    lw   ra, 4(sp)
    addi sp, sp, 8
    
    jalr zero, 0(ra)          # Return to func1

# --- Function 3: Tests BLT / BGE (Signed) ---
# a0 = 15
func3:
    # --- Stack Frame (Prologue) ---
    addi sp, sp, -8
    sw   ra, 4(sp)
    sw   s0, 0(sp)

    # --- Body ---
    mov  s0, a0               # s0 = 15
    addi t0, zero, 100        # t0 = 100
    addi t1, zero, -10        # t1 = -10
    
    # Test 1: 15 < 100 (signed) -> Taken
    blt  s0, t0, f3_blt_ok
    j    f3_fail
f3_blt_ok:

    # Test 2: 15 >= -10 (signed) -> Taken
    bge  s0, t1, f3_bge_ok
    j    f3_fail
f3_bge_ok:

    # Test 3: 100 < 15 (signed) -> Not Taken
    blt  t0, s0, f3_fail

    # Test 4: -10 >= 15 (signed) -> Not Taken
    bge  t1, s0, f3_fail
    
    # Modify value
    add  s0, s0, s0           # s0 = 15 + 15 = 30
    mov  a0, s0               # Pass 30 to func4
    
    # Call depth 4 -> 5
    jal  ra, func4
    
    j    f3_end
f3_fail:
    # If a branch test fails, loop infinitely
    beq  zero, zero, f3_fail
f3_end:

    # --- Stack Frame (Epilogue) ---
    lw   s0, 0(sp)
    lw   ra, 4(sp)
    addi sp, sp, 8
    
    jalr zero, 0(ra)          # Return to func2

# --- Function 4: Tests BLTU / BGEU (Unsigned) ---
# a0 = 30
func4:
    # --- Stack Frame (Prologue) ---
    addi sp, sp, -8
    sw   ra, 4(sp)
    sw   s0, 0(sp)

    # --- Body ---
    mov  s0, a0               # s0 = 30 (0x1E)
    addi t0, zero, 100        # t0 = 100 (0x64)
    addi t1, zero, -10        # t1 = -10 (0xFFFFFFF6)
    
    # Test 1: 30 < 100 (unsigned) -> Taken
    bltu s0, t0, f4_bltu_ok
    j    f4_fail
f4_bltu_ok:

    # Test 2: 30 < -10 (unsigned) -> (0x1E < 0xFF...F6) -> Taken
    bltu s0, t1, f4_bltu2_ok
    j    f4_fail
f4_bltu2_ok:

    # Test 3: 100 >= 30 (unsigned) -> Taken
    bgeu t0, s0, f4_bgeu_ok
    j    f4_fail
f4_bgeu_ok:

    # Test 4: -10 >= 30 (unsigned) -> (0xFF...F6 >= 0x1E) -> Taken
    bgeu t1, s0, f4_bgeu2_ok
    j    f4_fail
f4_bgeu2_ok:
    
    j    f4_end
f4_fail:
    beq  zero, zero, f4_fail # Infinite loop on failure
f4_end:

    # --- Stack Frame (Epilogue) ---
    lw   s0, 0(sp)
    lw   ra, 4(sp)
    addi sp, sp, 8
    
    jalr zero, 0(ra)          # Return to func3 (final return)