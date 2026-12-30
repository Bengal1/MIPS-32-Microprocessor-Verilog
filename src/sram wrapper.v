
`timescale 1ns / 1ps

module sram_wrapper (
    input  wire        clk,

    // Read interface
    input  wire        read_enable,
    input  wire [7:0]  read_address,
    output wire [31:0] read_data,

    // Write interface
    input  wire        write_enable,
    input  wire [7:0]  write_address,
    input  wire [31:0] write_data
);

    wire [63:0] sram_read_data;

    sky130_sram_1rw1r_64x256_8 u_sram (
        // Port 0: Write
        .clk0   (clk),
        .csb0   (~write_enable),
        .web0   (1'b0),
        .wmask0 (8'b0000_1111),
        .addr0  (write_address),
        .din0   ({32'b0, write_data}),
        .dout0  (),

        // Port 1: Read
        .clk1   (clk),
        .csb1   (~read_enable),
        .addr1  (read_address),
        .dout1  (sram_read_data)
    );

    assign read_data = sram_read_data[31:0];

endmodule
