`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Design Name : MIPS 32-bit
// Module Name : mips_top
//
// Description : Top-level module of the MIPS processor.
//               Connects instruction fetch, decode, execution,
//               memory access, and write-back logic.
//               Supports external instruction memory programming
//               and sequential data memory clearing.
//
// Inputs      : clk             - Clock signal
//               reset           - Resets CPU and initiates data memory clearing
//               program_mode    - Enables instruction memory programming
//                                 and holds the CPU in reset
//               program_address - Instruction memory write address
//               program_data    - 32-bit instruction to write
//
// Dependencies: program_counter.v, memory.v, control.v,
//               register_file.v, sign_extend.v, ALU.v
//
// Author      : Or Ben-Gal
//////////////////////////////////////////////////////////////////////////////////

`include "src/program_counter.v"
`include "src/dffram.v"
`include "src/control.v"
`include "src/register_file.v"
`include "src/sign_extend.v"
`include "src/ALU.v"

// --- Instruction Fields ---
`define opcode      instruction_register[31:26]
`define rs          instruction_register[25:21]
`define rt          instruction_register[20:16]

// R-type
`define rd          instruction_register[15:11]
`define shamt       instruction_register[10:6]
`define funct       instruction_register[5:0]

// I-type
`define immediate   instruction_register[15:0]

// J-type
`define address     instruction_register[25:0]


module mips_top (
    input wire        clk,
    input wire        reset,
    input wire        program_mode,
    input wire [31:0] program_address,
    input wire [31:0] program_data
);

// --- Instruction Fetch (IF) ---
wire [31:0] current_pc;
wire [31:0] instruction_register;
wire [31:0] setAddress;
wire        PCSrc;

wire data_clear_busy;
wire cpu_reset = reset | program_mode | data_clear_busy;

program_counter pc0 (
    .clk       (clk),
    .reset     (cpu_reset),
    .PCSrc     (PCSrc),
    .setAddress(setAddress),
    .current_pc(current_pc)
); 

wire [31:0] instruction_address;

assign instruction_address = program_mode
                           ? program_address
                           : current_pc;

dffram #(
    .ADDR_WIDTH(8), 
    .CLEAR_ON_RESET(0)
) instruction_memory0 (
    .clk            (clk),
    .reset          (reset),
    .access_address (instruction_address),
    .read_enable    (!program_mode),
    .write_enable   (program_mode),
    .write_data     (program_data),
    .read_data      (instruction_register),
    .clear_busy     ()
);

// --- Instruction Decode (ID) ---
wire        DstReg, ALUSrcB, RegWrite, MemtoReg, MemWrite;
wire        Jump, Branch, shamtFlag, JumpReg;
wire [5:0]  ALUOp, op;
wire [4:0]  WriteRegister;

wire [31:0] regA_data;
wire [31:0] regB_data;
wire [31:0] write_data;

assign op = (instruction_register)? `opcode : 6'b111111;

control ctrl0 (
    .Opcode    (op),
    .funct     (`funct),
    .DstReg    (DstReg),
    .ALUSrcB   (ALUSrcB),
    .RegWrite  (RegWrite),
    .MemtoReg  (MemtoReg),
    .MemWrite  (MemWrite),
    .Jump      (Jump),
    .Branch    (Branch),
    .shamtFlag (shamtFlag),
    .JumpReg   (JumpReg),
    .ALUOp     (ALUOp)
);

// Destination register selection
assign WriteRegister = (Jump | Branch) ? 5'b11111 :
                       (DstReg)        ? `rt :
                                         `rd;

register_file gpr0 (
    .clk          (clk),
    .reset        (cpu_reset),
    .read_reg1    (`rs),
    .read_reg2    (`rt),
    .write_reg    (WriteRegister),
    .write_data   (write_data),
    .write_enable (RegWrite),
    .read_data1   (regA_data),
    .read_data2   (regB_data)
);

// --- Execute (EX) ---
wire        BranchCondition;
wire        carry, zero, sign;
wire        ZeroExtend;

wire [31:0] imm_extended;
wire [31:0] alu_immediate;
wire [31:0] regA_data_ex;
wire [31:0] regB_data_ex;
wire [31:0] alu_result;

sign_extend sign_e0 (
    .src          (`immediate),
    .src_extended (imm_extended)
);

// Immediate extension selection
assign ZeroExtend =
    (`opcode == 6'b001100) ||  // ANDI
    (`opcode == 6'b001101) ||  // ORI
    (`opcode == 6'b001110);    // XORI

assign alu_immediate = ZeroExtend
                     ? {16'b0, `immediate}
                     : imm_extended;

// ALU operand selection
assign regA_data_ex = (shamtFlag) ? regB_data 
                                  : regA_data;
assign regB_data_ex = (shamtFlag)? {27'b0, `shamt} : 
                      (ALUSrcB)? alu_immediate : 
                      regB_data;

ALU alu0 (
    .operation (ALUOp),
    .operandA  (regA_data_ex),
    .operandB  (regB_data_ex),
    .result    (alu_result),
    .carry     (carry),
    .zero      (zero),
    .sign      (sign)
);

// Branch condition evaluation
assign BranchCondition = Branch & (zero ^ instruction_register[26]);

//--- Memory Access (MEM) ---
wire [31:0] MemReadData;

dffram #(
    .ADDR_WIDTH(8),
    .CLEAR_ON_RESET(1)
) data_dffram0 (
    .clk            (clk),
    .reset          (reset),
    .access_address (alu_result),
    .read_enable    (MemtoReg),
    .write_enable   (MemWrite && !program_mode),
    .write_data     (regB_data),
    .read_data      (MemReadData),
    .clear_busy     (data_clear_busy)
);                      


// --- Write Back (WB) ---

// Program counter source selection
assign PCSrc = (Jump | BranchCondition | JumpReg) ? 1'b1 : 1'b0;

// Register write-back data selection
assign write_data = (Jump | BranchCondition | JumpReg) ? current_pc + 1 :
                    (MemtoReg)                         ? MemReadData :
                                                         alu_result;

// Next program counter address
assign setAddress = (BranchCondition) ? imm_extended :
                    (Jump)            ? {current_pc[31:26], `address} :
                    (JumpReg)         ? alu_result :
                                        current_pc + 1;

endmodule
