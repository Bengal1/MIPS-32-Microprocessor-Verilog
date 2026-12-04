`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Design Name : MIPS 32-bit
// Module Name : ALU
//
// Description : Arithmetic Logic Unit (ALU) of the MIPS processor.
//               Supports arithmetic, logical, comparison, and shift operations.
//
// Outputs     : result - 32-bit ALU result
//               carry  - Carry/borrow flag
//               zero   - Indicates a zero result
//               sign   - Most significant bit of the result
//
// Dependencies: None
// Author      : Or Ben-Gal
//////////////////////////////////////////////////////////////////////////////////

module ALU (
    input  wire [5:0]  operation,
    input  wire [31:0] operandA,
    input  wire [31:0] operandB,

    output wire [31:0] result,
    output wire        carry, 
    output wire        zero, 
    output wire        sign
);

// --- ALU Operation Codes ---
localparam
    // Arithmetic operations
    add    = 6'b100000, addu   = 6'b100001, 
    sub    = 6'b100010, subu   = 6'b100011,
    // Logical operations 
    and_op = 6'b100100, or_op  = 6'b100101, 
    xor_op = 6'b100110, nor_op = 6'b100111, 
    // Comparison operations
    slt    = 6'b101010, sltu   = 6'b101011, 
    // Shift operations
    sll    = 6'b000000, srl    = 6'b000010, 
    sra    = 6'b000011;

reg [31:0] res;
reg        c_o;

// --- ALU Combinational Logic ---
always @(*) begin
    res = 32'b0;
    c_o = 1'b0;

    case (operation)
        // Arithmetic operations
        add:  {c_o, res} = $signed(operandA) + $signed(operandB);
        addu: {c_o, res} = {1'b0, operandA} + {1'b0, operandB};
        sub:  {c_o, res} = $signed(operandA) - $signed(operandB);
        subu: {c_o, res} = {1'b0, operandA} - {1'b0, operandB};
        
        // Logical operations
        and_op: res = operandA & operandB;
        or_op:  res = operandA | operandB;
        xor_op: res = operandA ^ operandB;
        nor_op: res = operandA ~| operandB;
        
        // Comparison operations
        slt:  res = ($signed(operandA) < $signed(operandB))? 32'b1 : 32'b0;
        sltu: res = (operandA < operandB)? 32'b1 : 32'b0;
        
        // Shift operations
        sll: res = operandA << operandB[4:0];
        srl: res = operandA >> operandB[4:0];
        sra: res = $signed(operandA) >>> operandB[4:0];
        
        // Unsupported operation
        default: begin 
            c_o = 1'b0;
            res = 32'b0;
        end
    endcase
end

// --- Output Assignments ---
assign result = res;
assign carry = c_o; 
assign zero = ~(|res); 
assign sign = res[31];

endmodule
