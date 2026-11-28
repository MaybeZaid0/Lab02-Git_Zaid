# ==============================================================================
# Task 2a / 2b: RISC-V Assembly Program with Stack and Three New Instructions
# New instructions implemented & demonstrated:
#   1. LUI (U-type)  - Load Upper Immediate
#   2. ORI (I-type)  - Bitwise OR Immediate
#   3. BLT (B-type)  - Branch if Less Than (signed)
#
# Hardware LED Demo Stages (1.0 s assembly delay between stages @ 1 MHz):
#   Stage 1: LEDs = 0x1003  (LD12 from LUI + LD1,LD0 = 3 from ORI)
#   Stage 2: LEDs = 0x0001  (LD0 only: signed BLT passed)
#   Stage 3: LEDs = 0x0005  (LD2,LD0 = 0101 = 5: recursive fib(5) with stack)
#   Stage 4: LEDs = 0x0015  (LD4 = Done via ORI + LD2,LD0 = 5, steady)
# ==============================================================================

main:
    lui  s5, 0xFFFF0          # s5 = 0xFFFF0000 (MMIO LED base)        [NEW: LUI]

    # --- Stage 1: Verify LUI and ORI (0x00001003 -> LD12 + LD1,LD0) ---
    lui  t0, 0x00001          # t0 = 0x00001000 (sets bit 12)          [NEW: LUI]
    ori  t0, t0, 3            # t0 = 0x00001003 (sets bits 1,0 = 3)    [NEW: ORI]
    sw   t0, 4(x0)            # DataMemory[1] = 0x00001003
    sw   t0, 4(s5)            # LEDs = 0x1003 (LD12, LD1, LD0)
    jal  ra, delay_1s         # Hold Stage 1 for 1.0 s

    # --- Stage 2: Verify signed BLT (0x0001 -> LD0 only) ---
    addi t1, x0, -3           # t1 = -3
    addi t2, x0, 2            # t2 =  2
    addi s4, x0, 0            # s4 =  0
    blt  t2, t1, blt_fail     # 2 < -3 is FALSE (not taken)            [NEW: BLT]
    blt  t1, t2, blt_pass     # -3 < 2 is TRUE  (taken)                [NEW: BLT]
blt_fail:
    addi s4, x0, -1           # Skipped when signed BLT works
    jal  x0, blt_done
blt_pass:
    ori  s4, x0, 1            # s4 = 1 (signed BLT verified)           [NEW: ORI]
blt_done:
    sw   s4, 8(x0)            # DataMemory[2] = 1
    sw   s4, 4(s5)            # LEDs = 0x0001 (LD0 only)
    jal  ra, delay_1s         # Hold Stage 2 for 1.0 s

    # --- Stage 3: Stack-based recursive fib(5) = 5 (0x0005 -> LD2,LD0) ---
    ori  sp, x0, 0x200        # sp = 512                               [NEW: ORI]
    addi a0, x0, 5            # a0 = 5 (compute fib(5) = 5)
    jal  ra, fib              # Call recursive fib(5), result in a0
    add  s2, a0, x0           # s2 = 5 (0x0005)
    sw   s2, 0(x0)            # DataMemory[0] = 5
    sw   s2, 4(s5)            # LEDs = 0x0005 (0101 binary = 5)
    jal  ra, delay_1s         # Hold Stage 3 for 1.0 s

    # --- Stage 4: Final ORI-tagged result (0x0015 -> LD4 + LD2,LD0) ---
    ori  s3, s2, 0x010        # s3 = 0x0010 | 5 = 0x0015               [NEW: ORI]
    sw   s3, 12(x0)           # DataMemory[3] = 0x0015
    sw   s3, 4(s5)            # LEDs = 0x0015 (LD4 = Done, LD2..LD0 = 5)

halt:
    beq  x0, x0, halt         # Hold forever until BTNC reset

# ------------------------------------------------------------------------------
# fib(a0): recursive Fibonacci using 12-byte stack frames
#   if (n < 2) return n;
#   return fib(n - 1) + fib(n - 2);
# ------------------------------------------------------------------------------
fib:
    addi t3, x0, 2            # t3 = 2
    blt  a0, t3, fib_base     # if (n < 2) return n                    [NEW: BLT]

    # Prologue: push ra, s0, s1 onto stack
    addi sp, sp, -12
    sw   ra, 8(sp)
    sw   s0, 4(sp)
    sw   s1, 0(sp)

    add  s0, a0, x0           # s0 = n
    addi a0, s0, -1           # a0 = n - 1
    jal  ra, fib              # a0 = fib(n - 1)
    add  s1, a0, x0           # s1 = fib(n - 1)

    addi a0, s0, -2           # a0 = n - 2
    jal  ra, fib              # a0 = fib(n - 2)
    add  a0, s1, a0           # a0 = fib(n - 1) + fib(n - 2)

    # Epilogue: pop s1, s0, ra and restore sp
    lw   s1, 0(sp)
    lw   s0, 4(sp)
    lw   ra, 8(sp)
    addi sp, sp, 12

fib_base:
    jalr x0, ra, 0            # return

# ------------------------------------------------------------------------------
# delay_1s: ~1.0 second assembly delay at 1 MHz (500,000 * 2 cycles = 1.0 s)
#   0x0007A120 = 500,000 (replaced with 2 iterations when SIM_FAST_DELAY = 1)
# ------------------------------------------------------------------------------
delay_1s:
    lui  t4, 0x0007A          # t4 = 0x0007A000                        [NEW: LUI]
    ori  t4, t4, 0x120        # t4 = 0x0007A120 = 500,000              [NEW: ORI]
delay_loop:
    addi t4, t4, -1
    bne  t4, x0, delay_loop
    jalr x0, ra, 0            # return
