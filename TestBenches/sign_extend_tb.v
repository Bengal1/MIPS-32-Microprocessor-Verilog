`timescale 1ns / 1ps

////////////////////////////////////////////////////////////////////////////////
// Design Name : MIPS-32
// Module Name : sign_extend_tb
// Author      : Or Ben-Gal
//
// Description:
//     Testbench for the Sign Extension module.
//     Tests 16-bit to 32-bit sign extension for positive and negative
//     values, boundary conditions, and individual bit positions.
//
// Dependencies:
//     src/sign_extend.v
////////////////////////////////////////////////////////////////////////////////

`include "src/sign_extend.v"

module sign_extend_tb;

    // =========================================================================
    // Signal Declarations
    // =========================================================================

    reg [15:0] src;

    wire [31:0] extended;

    // =========================================================================
    // Device Under Test
    // =========================================================================

    sign_extend DUT (
        .src          (src),
        .src_extended (extended)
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

            "\n[Input - 16 Bits]\n",
            " Binary          : %016b\n",
            " Decimal         : %0d\n",

            "\n[Output - 32 Bits]\n",
            " Binary          : %032b\n",
            " Decimal         : %0d\n",

            "============================================================\n"
        },
            $time,

            src,
            $signed(src),

            extended,
            $signed(extended)
        );

        // =====================================================================
        // Test 1: Boundary Values
        // =====================================================================

        $display("\n---------------- BOUNDARY VALUES ----------------");

        src = 16'b1111_1111_1111_1111;  // -1
        #10;

        src = 16'b0111_1111_1111_1111;  // Maximum positive value
        #10;

        src = 16'b1000_0000_0000_0000;  // Minimum negative value
        #10;

        src = 16'b0000_0000_0000_0000;  // Zero
        #10;

        src = 16'b0000_0000_0000_0001;  // Minimum positive value
        #10;

        // =====================================================================
        // Test 2: Walking-One Bit Pattern
        // =====================================================================

        $display("\n---------------- WALKING-ONE PATTERN ----------------");

        // Move a single set bit through all 16 bit positions.
        // Observe the sign extension when the sign bit is set.

        repeat (16) begin
            src = src * 2;
            #10;
        end

        // ---------------------------------------------------------------------
        // End Simulation
        // ---------------------------------------------------------------------

        $finish;

    end

endmodule