`timescale 1ns / 1ps

////////////////////////////////////////////////////////////////////////////////
// Design Name : MIPS-32
// Module Name : control_tb
// Author      : Or Ben-Gal
//
// Description:
//     Testbench for the processor Control Unit.
//     Tests instruction decoding and control signal generation for
//     R-type, I-type, and J-type instructions, including invalid opcodes.
//
// Dependencies:
//     src/control.v
////////////////////////////////////////////////////////////////////////////////

`include "src/control.v"

module control_tb;

    // =========================================================================
    // Signal Declarations
    // =========================================================================

    reg [5:0] opcode;
    reg [5:0] funct;

    wire dst_reg;
    wire alu_src_b;
    wire reg_write;
    wire mem_reg;
    wire mem_write;
    wire jump;
    wire branch;
    wire shamt;
    wire jr;

    wire [5:0] aluop;

    // =========================================================================
    // Device Under Test
    // =========================================================================

    control DUT (
        .Opcode    (opcode),
        .funct     (funct),
        .DstReg    (dst_reg),
        .ALUSrcB   (alu_src_b),
        .RegWrite  (reg_write),
        .MemtoReg  (mem_reg),
        .MemWrite  (mem_write),
        .Jump      (jump),
        .Branch    (branch),
        .shamtFlag (shamt),
        .JumpReg   (jr),
        .ALUOp     (aluop)
    );


    // =========================================================================
    // Simulation
    // =========================================================================

    initial begin

        // ---------------------------------------------------------------------
        // Signal Monitoring
        // ---------------------------------------------------------------------

        $monitor({
            "\n============================================================\n",
            " Time: %0t\n",
            "============================================================\n",

            "\n[Instruction Decoding]\n",
            " Opcode          : %06b\n",
            " Function        : %06b\n",

            "\n[Register Control]\n",
            " DstReg          : %b\n",
            " RegWrite        : %b\n",

            "\n[ALU Control]\n",
            " ALUOp           : %06b\n",
            " ALUSrcB         : %b\n",
            " shamtFlag       : %b\n",

            "\n[Memory Control]\n",
            " MemtoReg        : %b\n",
            " MemWrite        : %b\n",

            "\n[Program Flow Control]\n",
            " Jump            : %b\n",
            " Branch          : %b\n",
            " JumpReg         : %b\n",

            "============================================================\n"
        },
            $time,

            DUT.Opcode,
            DUT.funct,

            DUT.DstReg,
            DUT.RegWrite,

            DUT.ALUOp,
            DUT.ALUSrcB,
            DUT.shamtFlag,

            DUT.MemtoReg,
            DUT.MemWrite,

            DUT.Jump,
            DUT.Branch,
            DUT.JumpReg
        );

        // =====================================================================
        // R-Type Instructions
        // =====================================================================

        $display("\n------------- R-TYPE INSTRUCTIONS -------------");

        opcode = 6'b000000;

        funct = 6'b100000;   // ADD
        #10;

        funct = 6'b100010;   // SUB
        #10;

        funct = 6'b100110;   // XOR
        #10;

        funct = 6'b000000;   // SLL
        #10;

        funct = 6'b000110;   // SRLV
        #10;

        funct = 6'b001000;   // JR
        #10;

        // =====================================================================
        // I-Type Instructions
        // =====================================================================

        $display("\n------------- I-TYPE INSTRUCTIONS -------------");

        funct = 6'b000000;

        opcode = 6'b001000;  // ADDI
        #10;

        opcode = 6'b001001;  // ADDIU
        #10;

        opcode = 6'b100000;  // Invalid/unsupported opcode
        #10;

        opcode = 6'b001100;  // ANDI
        #10;

        opcode = 6'b001101;  // ORI
        #10;

        opcode = 6'b111111;  // Invalid/unsupported opcode
        #10;

        opcode = 6'b001110;  // XORI
        #10;

        opcode = 6'b001111;  // LUI
        #10;

        opcode = 6'b100011;  // LW
        #10;

        opcode = 6'b110000;  // Invalid/unsupported opcode
        #10;

        opcode = 6'b101011;  // SW
        #10;

        opcode = 6'b000100;  // BEQ
        #10;

        opcode = 6'b000101;  // BNE
        #10;

        opcode = 6'b001010;  // SLTI
        #10;

        opcode = 6'b000001;  // Invalid/unsupported opcode
        #10;

        opcode = 6'b001011;  // SLTIU
        #10;

        // =====================================================================
        // J-Type Instructions
        // =====================================================================

        $display("\n------------- J-TYPE INSTRUCTIONS -------------");

        opcode = 6'b000010;  // J
        #10;

        opcode = 6'b000011;  // JAL
        #10;

        opcode = 6'b101010;  // Invalid/unsupported opcode
        #10;

        // ---------------------------------------------------------------------
        // End Simulation
        // ---------------------------------------------------------------------

        $finish;

    end

endmodule