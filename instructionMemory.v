`timescale 1ns / 1ps

module instructionMemory #(
    parameter OPERAND_LENGTH = 31,
    parameter SIM_FAST_DELAY = 0
)(
    input  wire [OPERAND_LENGTH:0] instAddress,
    output reg  [31:0]             instruction
);

    always @(*) begin
        case (instAddress)
            32'h000: instruction = 32'hFFFF0AB7; // lui  s5, 0xFFFF0
            32'h004: instruction = 32'h000012B7; // lui  t0, 0x00001
            32'h008: instruction = 32'h0032E293; // ori  t0, t0, 3
            32'h00C: instruction = 32'h00502223; // sw   t0, 4(x0)
            32'h010: instruction = 32'h005AA223; // sw   t0, 4(s5)
            32'h014: instruction = 32'h0A4000EF; // jal  ra, delay_1s
            32'h018: instruction = 32'hFFD00313; // addi t1, x0, -3
            32'h01C: instruction = 32'h00200393; // addi t2, x0, 2
            32'h020: instruction = 32'h00000A13; // addi s4, x0, 0
            32'h024: instruction = 32'h0063C463; // blt  t2, t1, blt_fail
            32'h028: instruction = 32'h00734663; // blt  t1, t2, blt_pass
            32'h02C: instruction = 32'hFFF00A13; // addi s4, x0, -1
            32'h030: instruction = 32'h0080006F; // jal  x0, blt_done
            32'h034: instruction = 32'h00106A13; // ori  s4, x0, 1
            32'h038: instruction = 32'h01402423; // sw   s4, 8(x0)
            32'h03C: instruction = 32'h014AA223; // sw   s4, 4(s5)
            32'h040: instruction = 32'h078000EF; // jal  ra, delay_1s
            32'h044: instruction = 32'h20006113; // ori  sp, x0, 0x200
            32'h048: instruction = 32'h00500513; // addi a0, x0, 5
            32'h04C: instruction = 32'h024000EF; // jal  ra, fib
            32'h050: instruction = 32'h00050933; // add  s2, a0, x0
            32'h054: instruction = 32'h01202023; // sw   s2, 0(x0)
            32'h058: instruction = 32'h012AA223; // sw   s2, 4(s5)
            32'h05C: instruction = 32'h05C000EF; // jal  ra, delay_1s
            32'h060: instruction = 32'h01096993; // ori  s3, s2, 0x010
            32'h064: instruction = 32'h01302623; // sw   s3, 12(x0)
            32'h068: instruction = 32'h013AA223; // sw   s3, 4(s5)
            32'h06C: instruction = 32'h00000063; // beq  x0, x0, halt
            32'h070: instruction = 32'h00200E13; // addi t3, x0, 2
            32'h074: instruction = 32'h05C54063; // blt  a0, t3, fib_base
            32'h078: instruction = 32'hFF410113; // addi sp, sp, -12
            32'h07C: instruction = 32'h00112423; // sw   ra, 8(sp)
            32'h080: instruction = 32'h00812223; // sw   s0, 4(sp)
            32'h084: instruction = 32'h00912023; // sw   s1, 0(sp)
            32'h088: instruction = 32'h00050433; // add  s0, a0, x0
            32'h08C: instruction = 32'hFFF40513; // addi a0, s0, -1
            32'h090: instruction = 32'hFE1FF0EF; // jal  ra, fib
            32'h094: instruction = 32'h000504B3; // add  s1, a0, x0
            32'h098: instruction = 32'hFFE40513; // addi a0, s0, -2
            32'h09C: instruction = 32'hFD5FF0EF; // jal  ra, fib
            32'h0A0: instruction = 32'h00A48533; // add  a0, s1, a0
            32'h0A4: instruction = 32'h00012483; // lw   s1, 0(sp)
            32'h0A8: instruction = 32'h00412403; // lw   s0, 4(sp)
            32'h0AC: instruction = 32'h00812083; // lw   ra, 8(sp)
            32'h0B0: instruction = 32'h00C10113; // addi sp, sp, 12
            32'h0B4: instruction = 32'h00008067; // jalr x0, ra, 0
            32'h0B8: instruction = SIM_FAST_DELAY ? 32'h00000EB7 : 32'h0007AEB7; // lui  t4, 0x0007A
            32'h0BC: instruction = SIM_FAST_DELAY ? 32'h002EEE93 : 32'h120EEE93; // ori  t4, t4, 0x120
            32'h0C0: instruction = 32'hFFFE8E93; // addi t4, t4, -1
            32'h0C4: instruction = 32'hFE0E9EE3; // bne  t4, x0, delay_loop
            32'h0C8: instruction = 32'h00008067; // jalr x0, ra, 0
            default: instruction = 32'h00000013; // NOP
        endcase
    end

endmodule