`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Design Name : MIPS 32-bit
// Module Name : program_counter
//
// Description : Program Counter (PC) of the MIPS processor.
//               Stores and updates the address of the current instruction.
//
// Inputs      : clk        - Clock signal
//               reset      - Asynchronous reset
//               PCSrc      - Selects sequential or target address
//               setAddress - Target address for jump/branch
//
// Outputs     : current_pc - Current program counter value
//
// Dependencies: None
// Author      : Or Ben-Gal
//////////////////////////////////////////////////////////////////////////////////

module program_counter (
    input  wire        clk,
    input  wire        reset,
    input  wire        PCSrc,
    input  wire [31:0] setAddress,
    
    output wire [31:0] current_pc
);

// --- Internal Signals ---    
reg [31:0] PC;

// --- Program Counter Update ---
always @(posedge clk or posedge reset) begin 
    if (reset) begin 
        PC <= 32'b0;
    end
    else if (PCSrc == 1'b1) begin
        PC <= setAddress;
    end
    else begin 
        PC <= PC + 32'd1;
    end
end

// --- Output Assignment ---
assign current_pc = PC;

endmodule