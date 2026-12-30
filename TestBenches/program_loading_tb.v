
`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Design Name : MIPS 32-bit
// Module Name : program_loading_tb
//
// Description : Verifies instruction memory programming and execution.
//               Loads a program through the external programming interface,
//               executes it, and checks the result in data memory.
//
// Dependencies: mips_top.v
//
// Author      : Or Ben-Gal
//////////////////////////////////////////////////////////////////////////////////

`include "mips_top.v"

module program_loading_tb;

    // --- Signal Declarations ---
    reg clk = 1'b0;
    reg reset = 1'b0;

    reg        program_mode = 1'b1;
    reg [31:0] program_address = 32'b0;
    reg [31:0] program_data = 32'b0;

    // --- Device Under Test ---
    mips_top DUT (
        .clk            (clk),
        .reset          (reset),
        .program_mode   (program_mode),
        .program_address(program_address),
        .program_data   (program_data)
    );

    // --- Clock Generation ---
    always #5 clk = ~clk;

    // --- Instruction Loading Task ---
    task load_instruction;
        input [31:0] address;
        input [31:0] instruction;

        begin
            @(negedge clk);

            program_address = address;
            program_data = instruction;

            @(posedge clk);
            #1;

            $display(
                "Loaded instruction at address %0d: %h",
                address, instruction
            );
        end
    endtask

    // --- Test Procedure ---
    initial begin

        $dumpfile("build/program_loading_wave.vcd");
        $dumpvars(0, program_loading_tb);

        // -------------------------------------------------
        // Step 1: Enter Programming Mode
        // -------------------------------------------------

        $display("\n--- Programming Mode ---");

        // CPU remains in reset while program_mode = 1.
        // Load instructions on successive clock cycles.

        // ADDI $8, $0, 5
        load_instruction(
            32'd0,
            {6'b001000, 5'd0, 5'd8, 16'd5}
        );

        // ADDI $9, $0, 3
        load_instruction(
            32'd1,
            {6'b001000, 5'd0, 5'd9, 16'd3}
        );

        // ADD $10, $8, $9
        load_instruction(
            32'd2,
            {6'b000000, 5'd8, 5'd9, 5'd10, 5'd0, 6'b100000}
        );

        // SW $10, 0($0)
        load_instruction(
            32'd3,
            {6'b101011, 5'd0, 5'd10, 16'd0}
        );

        // -------------------------------------------------
        // Step 2: Start CPU Execution
        // -------------------------------------------------

        @(negedge clk);

        program_mode = 1'b0;

        $display("\n--- Execution Mode ---");

        // Execute four instructions.
        repeat (4) @(posedge clk);
        #1;

        // -------------------------------------------------
        // Step 3: Verify Results
        // -------------------------------------------------

        $display("\n--- Verification ---");

        $display("Register $8  = %0d", DUT.gpr0.registers[8]);
        $display("Register $9  = %0d", DUT.gpr0.registers[9]);
        $display("Register $10 = %0d", DUT.gpr0.registers[10]);

        $display(
            "Data Memory[0] = %0d",
            DUT.data_memory0.mem_array[0]
        );

        if (
            DUT.gpr0.registers[8] === 32'd5 &&
            DUT.gpr0.registers[9] === 32'd3 &&
            DUT.gpr0.registers[10] === 32'd8 &&
            DUT.data_memory0.mem_array[0] === 32'd8
        ) begin
            $display("\nPROGRAM LOADING TEST: PASS");
        end
        else begin
            $display("\nPROGRAM LOADING TEST: FAIL");
            $fatal(1, "Incorrect execution result");
        end

        $finish;
    end

    // --- Timeout Protection ---
    initial begin
        #1000;
        $fatal(1, "Simulation timeout");
    end

endmodule
