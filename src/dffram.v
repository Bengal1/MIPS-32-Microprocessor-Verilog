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
    parameter ADDR_WIDTH = 8,
    parameter CLEAR_ON_RESET = 0
)(
     input  wire        clk,
    input  wire        reset,
    input  wire [31:0] access_address,
    input  wire        read_enable,
    input  wire        write_enable,
    input  wire [31:0] write_data,

    output wire [31:0] read_data,
    output wire        clear_busy
);
    // --- Memory Configuration ---
    localparam DEPTH = 1 << ADDR_WIDTH;

    reg [31:0] mem_array [0:DEPTH-1];

    // --- Address Decoding ---
    wire [ADDR_WIDTH-1:0] addr;
    wire                  valid_addr;
    
    assign addr       = access_address[ADDR_WIDTH-1:0];
    assign valid_addr = ~(|access_address[31:ADDR_WIDTH]);

    // --- Memory Clearing and Synchronous Write ---
    generate
        if (CLEAR_ON_RESET) begin : WITH_CLEAR

            reg clearing = 1'b0;
            reg [ADDR_WIDTH-1:0] clear_addr = 0;

            assign clear_busy = clearing;

            always @(posedge clk) begin
                if (reset) begin
                    clearing   <= 1'b1;
                    clear_addr <= 0;
                end
                else if (clearing) begin
                    mem_array[clear_addr] <= 32'b0;

                    if (clear_addr == DEPTH - 1)
                        clearing <= 1'b0;
                    else
                        clear_addr <= clear_addr + 1'b1;
                end
                else if (write_enable && valid_addr) begin
                    mem_array[addr] <= write_data;
                end
            end

        end
        else begin : WITHOUT_CLEAR

            assign clear_busy = 1'b0;

            always @(posedge clk) begin
                if (write_enable && !reset && valid_addr)
                    mem_array[addr] <= write_data;
            end

        end
    endgenerate


    // --- Asynchronous Read ---
    assign read_data = (read_enable && !reset && !clear_busy && valid_addr) 
                     ? mem_array[addr] 
                     : 32'b0;

endmodule