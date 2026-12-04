`timescale 1ns / 1ps

////////////////////////////////////////////////////////////////////////////////
// Design Name : MIPS-32
// Module Name : memory_tb
// Author      : Or Ben-Gal
//
// Description:
//     Testbench for the Memory module.
//     Tests memory reset, write operations, read operations,
//     and disabled memory access.
//
// Dependencies:
//     src/memory.v
////////////////////////////////////////////////////////////////////////////////

`include "src/memory.v"

module memory_tb;

    // =========================================================================
    // Signal Declarations
    // =========================================================================

    reg clk = 1'b0;

    reg reset;
    reg r_en;
    reg w_en;

    reg [31:0] address;
    reg [31:0] w_data;

    wire [31:0] r_data;

    // =========================================================================
    // Device Under Test
    // =========================================================================

    memory DUT (
        .clk            (clk),
        .reset          (reset),
        .access_address (address),
        .read_enable    (r_en),
        .write_enable   (w_en),
        .write_data     (w_data),
        .read_data      (r_data)
    );

    // =========================================================================
    // Clock Generation
    // =========================================================================

    always #5 clk = ~clk;

    // =========================================================================
    // Simulation
    // =========================================================================

    initial begin

        // ---------------------------------------------------------------------
        // Signal Monitoring
        // ---------------------------------------------------------------------

        $monitor({
            "\n============================================================\n",
            " Time: %0t | Reset: %b\n",
            "============================================================\n",

            "\n[Memory Control]\n",
            " Address         : %032b\n",
            " Read Enable     : %b\n",
            " Write Enable    : %b\n",

            "\n[Memory Data]\n",
            " Write Data      : %032b\n",
            " Read Data       : %032b\n",

            "============================================================\n"
        },
            $time,
            DUT.reset,

            DUT.access_address,
            DUT.read_enable,
            DUT.write_enable,

            DUT.write_data,
            DUT.read_data
        );

        // =====================================================================
        // Memory Reset
        // =====================================================================

        $display("\n---------------- MEMORY RESET ----------------");

        reset = 1'b1;
        #20;

        reset = 1'b0;
        #10;

        // =====================================================================
        // Write Operations
        // =====================================================================

        $display("\n---------------- MEMORY WRITE ----------------");

        address = 32'b0000_0000_0000_0000_0000_0000_0000_0001;
        w_data  = 32'b1000_0000_0000_0000_0000_0000_0000_0000;

        w_en = 1'b1;
        r_en = 1'b0;

        // Write data to successive power-of-two addresses.
        // Double the address and halve the data at each iteration.

        repeat (16) begin
            #10;

            address = address * 2;
            w_data  = w_data / 2;
        end

        #10;

        // =====================================================================
        // Read Operations
        // =====================================================================

        $display("\n---------------- MEMORY READ -----------------");

        address = 32'b0000_0000_0000_0000_0000_0000_0000_0001;

        w_en = 1'b0;
        r_en = 1'b1;

        // Read data from the previously accessed memory addresses.

        repeat (16) begin
            #10;

            address = address * 2;
        end

        #10;

        // =====================================================================
        // Disabled Memory Access
        // =====================================================================

        $display("\n------------ DISABLED MEMORY ACCESS ------------");

        w_en = 1'b0;
        r_en = 1'b0;

        #10;

        // ---------------------------------------------------------------------
        // End Simulation
        // ---------------------------------------------------------------------

        $finish;

    end

endmodule