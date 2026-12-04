`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Design Name : MIPS 32-bit
// Module Name : memory
//
// Description : Parameterized 32-bit RAM module with synchronous write
//               and asynchronous read.
//
// Parameters  : ADDR_WIDTH - Memory address width (default: 8 bits)
//
// Inputs      : clk            - Clock signal
//               reset          - Disables memory access when asserted
//               access_address - 32-bit memory address
//               read_enable    - Enables memory read
//               write_enable   - Enables memory write
//               write_data     - 32-bit data to write
//
// Outputs     : read_data      - 32-bit memory read output
//
// Dependencies: None
// Author      : Or Ben-Gal
//////////////////////////////////////////////////////////////////////////////////

module memory #(
    parameter ADDR_WIDTH = 8
)(
    input  wire        clk,
    input  wire        reset,
    input  wire [31:0] access_address,
    input  wire        read_enable,
    input  wire        write_enable,
    input  wire [31:0] write_data,
    
    output wire [31:0] read_data
);
    // --- Memory Configuration ---
    localparam DEPTH = 1 << ADDR_WIDTH;

    reg [31:0] mem_array [0:DEPTH-1];

    // --- Address Decoding ---
    wire [ADDR_WIDTH-1:0] addr;
    wire                  valid_addr;
    
    assign addr       = access_address[ADDR_WIDTH-1:0];
    assign valid_addr = (access_address < DEPTH);

    // --- Synchronous Write ---
    always @(posedge clk) begin
        if (write_enable && !reset && valid_addr)
            mem_array[addr] <= write_data;
    end

    // --- Asynchronous Read ---
    assign read_data = (read_enable && !reset && valid_addr) 
                     ? mem_array[addr] 
                     : 32'b0;

endmodule