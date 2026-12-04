`timescale 1ns / 1ps

////////////////////////////////////////////////////////////////////////////////
// Design Name : MIPS-32
// Module Name : register_file_tb
// Author      : Or Ben-Gal
//
// Description:
//     Testbench for the Register File module.
//     Tests register reset, dual-port read operations, register write
//     operations, and disabled write access.
//
// Dependencies:
//     src/register_file.v
////////////////////////////////////////////////////////////////////////////////

`include "src/register_file.v"

module register_file_tb;

    // =========================================================================
    // Signal Declarations
    // =========================================================================

    reg clk   = 1'b0;
    reg reset = 1'b0;
    reg w_en  = 1'b0;

    reg [4:0] reg1;
    reg [4:0] reg2;
    reg [4:0] w_reg;

    reg [31:0] w_data;

    wire [31:0] data1;
    wire [31:0] data2;

    // =========================================================================
    // Device Under Test
    // =========================================================================

    register_file DUT (
        .clk          (clk),
        .reset        (reset),
        .read_reg1    (reg1),
        .read_reg2    (reg2),
        .write_reg    (w_reg),
        .write_data   (w_data),
        .write_enable (w_en),
        .read_data1   (data1),
        .read_data2   (data2)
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

            "\n[Register Selection]\n",
            " Read Register 1 : %05b\n",
            " Read Register 2 : %05b\n",
            " Write Register  : %05b\n",

            "\n[Write Port]\n",
            " Write Enable    : %b\n",
            " Write Data      : %032b\n",

            "\n[Read Ports]\n",
            " Read Data 1     : %032b\n",
            " Read Data 2     : %032b\n",

            "============================================================\n"
        },
            $time,
            DUT.reset,

            DUT.read_reg1,
            DUT.read_reg2,
            DUT.write_reg,

            DUT.write_enable,
            DUT.write_data,

            DUT.read_data1,
            DUT.read_data2
        );

        // =====================================================================
        // Test 1: Register File Reset
        // =====================================================================

        $display("\n---------------- REGISTER FILE RESET ----------------");

        reset = 1'b1;
        #20;

        reset = 1'b0;
        #10;

        // =====================================================================
        // Test 2: Dual-Port Read Operations
        // =====================================================================

        $display("\n---------------- DUAL-PORT READ ----------------");

        reg1  = 0;
        reg2  = 1;
        w_reg = 0;
        w_en  = 1'b0;

        // Read all 32 registers using both read ports.
        // Port 1 reads even registers, while port 2 reads odd registers.

        repeat (15) begin
            #10;

            reg1 = reg1 + 2;
            reg2 = reg2 + 2;
        end

        #10;

        // =====================================================================
        // Test 3: Single Register Write
        // =====================================================================

        $display("\n---------------- SINGLE REGISTER WRITE ----------------");

        reg1  = 0;
        reg2  = 5;
        w_reg = 5;
        w_en  = 1'b1;

        w_data = 32'b1010_1010_1010_1010_1010_1010_1010_1010;
        #10;

        // =====================================================================
        // Test 4: Sequential Register Write and Read
        // =====================================================================

        $display("\n---------------- SEQUENTIAL WRITE AND READ ----------------");

        w_reg  = 1;
        w_data = 32'b0000_0000_0000_0000_0000_0000_0000_0001;

        // Write a progressively shifted bit pattern to registers 1-31.
        // Update the first read port to observe the written register.

        repeat (31) begin
            #10;

            reg1   = w_reg;
            w_reg  = w_reg + 1;
            w_data = w_data * 2;
        end

        #10;

        // =====================================================================
        // Test 5: Disabled Write Access and Register Zero Read
        // =====================================================================

        $display("\n---------------- DISABLED WRITE ACCESS ----------------");

        reg1  = w_reg;
        w_reg = 0;
        w_en  = 1'b0;
        #10;

        reg2 = 0;
        #10;

        // ---------------------------------------------------------------------
        // End Simulation
        // ---------------------------------------------------------------------

        $finish;

    end

endmodule