`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Design Name : MIPS 32-bit
// Module Name : control
//
// Description : Control unit of the MIPS processor.
//               Decodes instructions and generates control signals.
//
// Inputs      : Opcode    - 6-bit instruction opcode
//               funct     - 6-bit R-type function code
//
// Outputs     : DstReg    - Selects destination register (rt/rd)
//               ALUSrcB   - Selects ALU operand B (register/immediate)
//               RegWrite  - Enables register file write
//               MemtoReg  - Selects memory data for write-back and enables read
//               MemWrite  - Enables memory write
//               Jump      - Indicates J/JAL instruction
//               Branch    - Indicates BEQ/BNE instruction
//               shamtFlag - Selects shift amount field
//               JumpReg   - Indicates JR/JALR instruction
//               ALUOp     - ALU operation code
//
// Dependencies: None
// Author      : Or Ben-Gal
//////////////////////////////////////////////////////////////////////////////////

module control (
    input  wire [5:0] Opcode,
    input  wire [5:0] funct,

    output wire       DstReg, 
    output wire       ALUSrcB,
    output wire       RegWrite, 
    output wire       MemtoReg, 
    output wire       MemWrite, 
    output wire       Jump,
    output wire       Branch, 
    output wire       shamtFlag, 
    output wire       JumpReg,
    output wire [5:0] ALUOp
);

// --- Internal Signals ---
reg [5:0] ALUOp_t;

wire ValidRType;

assign ValidRType =
    (Opcode == 6'b000000) &&
    (
        (funct[5:3] == 3'b100) ||  // ADD, SUB, AND, OR, etc.
        (funct[5:1] == 5'b10101) || // SLT, SLTU
        (funct == 6'b000000) ||    // SLL
        (funct == 6'b000010) ||    // SRL
        (funct == 6'b000011) ||    // SRA
        (funct == 6'b000100) ||    // SLLV
        (funct == 6'b000110) ||    // SRLV
        (funct == 6'b000111) ||    // SRAV
        (funct == 6'b001001)       // JALR
    );


// --- Control Signal Decoding ---
assign DstReg = (Opcode != 6'b000000); // R-type

assign ALUSrcB =
    (Opcode[5:1] == 5'b00100) || // ADDI, ADDIU
    (Opcode[5:1] == 5'b00101) || // SLTI, SLTIU
    (Opcode[5:1] == 5'b00110) || // ANDI, ORI
    (Opcode == 6'b001110) ||     // XORI
    (Opcode == 6'b100011) ||     // LW
    (Opcode == 6'b101011);       // SW

assign RegWrite =
    ValidRType ||
    (Opcode[5:1] == 5'b00100) || // ADDI, ADDIU
    (Opcode[5:1] == 5'b00101) || // SLTI, SLTIU
    (Opcode == 6'b001100) ||     // ANDI
    (Opcode == 6'b001101) ||     // ORI
    (Opcode == 6'b001110) ||     // XORI
    (Opcode == 6'b100011) ||     // LW
    (Opcode == 6'b000011);       // JAL

assign MemtoReg = (Opcode == 6'b100011);
assign MemWrite = (Opcode == 6'b101011);
assign Jump = (Opcode[5:1] == 5'b00001);
assign Branch = (Opcode[5:1] == 5'b00010);

assign shamtFlag =
    (Opcode == 6'b000000) &&
    ((funct == 6'b000000) ||
     (funct == 6'b000010) ||
     (funct == 6'b000011));

assign JumpReg = (Opcode == 6'b0) && (funct[5:1] == 5'b00100);

// --- ALU Operation Decoding ---
always @(*) begin 
    casez ({Opcode, funct})
        // Jump register instructions - jr, jalr
        {6'b000000, 6'b00100?}: ALUOp_t = 6'b100000;
        
        // Variable shift instructions - sllv, srlv, srav
        {6'b000000, 6'b0001?0}, 
        {6'b000000, 6'b000111}: ALUOp_t = funct & 6'b111011;
        
        // R-type instructions - add, sub, and, or, xor, nor, slt, sltu
        {6'b000000, 6'b??????}: ALUOp_t = funct;
        
        // Set-less-than immediate operations - slti, sltiu
        {6'b00101?, 6'b??????}: ALUOp_t = Opcode + 6'b100000;
        
        // Branch instructions - beq, bne
        {6'b00010?, 6'b??????}: ALUOp_t = 6'b100010;
        
        // I-type instructions - addi, addiu, andi, ori, xori
        {6'b00100?, 6'b??????},
        {6'b00110?, 6'b??????},
        {6'b001110, 6'b??????}:
            ALUOp_t = (Opcode & 6'b110111) + 6'b100000;
        
        // Memory instructions - lw, sw
        {6'b100011, 6'b??????},
        {6'b101011, 6'b??????}: ALUOp_t = 6'b100000;

        // Unsupported instruction
        default: ALUOp_t = 6'b111111;
    endcase
end

// --- Output Assignment ---
assign ALUOp = ALUOp_t;

endmodule
