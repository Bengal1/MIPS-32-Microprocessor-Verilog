`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Design Name : MIPS 32-bit
// Module Name : register_file
//
// Description : 32 general-purpose registers, each 32 bits wide.
//               Supports two asynchronous reads and one synchronous write.
//
// Inputs      : clk          - Clock signal
//               reset        - Synchronous reset
//               read_reg1    - First source register address
//               read_reg2    - Second source register address
//               write_reg    - Destination register address
//               write_data   - Data to write
//               write_enable - Enables register write
//
// Outputs     : read_data1   - First source register value
//               read_data2   - Second source register value
//
// Dependencies: None
// Author      : Or Ben-Gal
//////////////////////////////////////////////////////////////////////////////////

module register_file (
    input  wire        clk,
    input  wire        reset,
    input  wire [4:0]  read_reg1,
    input  wire [4:0]  read_reg2,
    input  wire [4:0]  write_reg,
    input  wire [31:0] write_data,
    input  wire        write_enable,
    
    output wire [31:0] read_data1,
    output wire [31:0] read_data2
);

    // --- Register Array ---
    reg [31:0] registers [31:0];

    integer r;

    // --- Asynchronous Read ---
    assign read_data1 = (read_reg1 == 5'b0) ? 32'b0 : registers[read_reg1];
    assign read_data2 = (read_reg2 == 5'b0) ? 32'b0 : registers[read_reg2];

    // --- Synchronous Write and Reset ---
    always @ (posedge clk) begin
        if (reset) begin
            for (r = 0; r < 32; r = r + 1) 
                registers[r] <= 32'b0;
        end
        else if (write_enable && (write_reg != 5'b0)) begin
            registers[write_reg] <= write_data;
        end
    end

endmodule