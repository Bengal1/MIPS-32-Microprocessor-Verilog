
`timescale 1ns / 1ps

////////////////////////////////////////////////////////////////////////////////
// Design Name : MIPS-32
// Module Name : mips_top_tb
// Author      : Or Ben-Gal
//
// Description:
//     Top-level testbench for the MIPS-32 processor.
//     Verifies arithmetic, logical, memory, branch, and jump operations.
//
// Dependencies:
//     mips_top.v
//     src/memory.v
//     src/program_counter.v
//     src/register_file.v
//     src/ALU.v
//     src/sign_extend.v
//     src/control.v
////////////////////////////////////////////////////////////////////////////////

`include "mips_top.v"

module mips_top_tb;

    // =========================================================================
    // Signal Declarations
    // =========================================================================

    reg clk   = 1'b0;
    reg reset = 1'b0;

    // Programming interface (disabled for existing tests)
    reg        program_mode    = 1'b0;
    reg [31:0] program_address = 32'b0;
    reg [31:0] program_data    = 32'b0;

    integer f;
    integer i;

    // =========================================================================
    // Device Under Test
    // =========================================================================

    mips_top DUT (
        .clk            (clk),
        .reset          (reset),
        .program_mode   (program_mode),
        .program_address(program_address),
        .program_data   (program_data)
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
        // Waveform Configuration
        // ---------------------------------------------------------------------

        $dumpfile("build/mips_wave.vcd");
        $dumpvars(0, mips_top_tb);

        // ---------------------------------------------------------------------
        // Signal Monitoring
        // ---------------------------------------------------------------------

        $monitor({
            "\n============================================================\n",
            " Time: %0t | Reset: %b\n",
            "============================================================\n",

            "\n[Instruction Fetch]\n",
            " PC              : %032b\n",
            " Instruction     : %032b\n",

            "\n[Control Signals]\n",
            " ALUOp           : %b\n",
            " DstReg          : %b\n",
            " RegWrite        : %b\n",
            " ALUSrcB         : %b\n",
            " BranchTaken     : %b\n",
            " Jump            : %b\n",
            " MemtoReg        : %b\n",
            " MemWrite        : %b\n",
            " JumpReg         : %b\n",

            "\n[Execution]\n",
            " Register A      : %032b\n",
            " Register B      : %032b\n",
            " ALU Result      : %032b\n",
            " Immediate       : %032b\n",

            "\n[Memory and Writeback]\n",
            " Write Data      : %032b\n",
            " Memory Read     : %032b\n",

            "\n[Next PC]\n",
            " PCSrc           : %b\n",
            " Set Address     : %032b\n",

            "============================================================\n"
        },
            $time,
            DUT.reset,

            DUT.current_pc,
            DUT.instruction_register,

            DUT.ALUOp,
            DUT.DstReg,
            DUT.RegWrite,
            DUT.ALUSrcB,
            DUT.BranchCondition,
            DUT.Jump,
            DUT.MemtoReg,
            DUT.MemWrite,
            DUT.JumpReg,

            DUT.regA_data_ex,
            DUT.regB_data_ex,
            DUT.alu_result,
            DUT.imm_extended,

            DUT.write_data,
            DUT.MemReadData,

            DUT.PCSrc,
            DUT.setAddress
        );

        
        // ---------------------------------------------------------------------
        // Test 1: Countdown
        // Instructions: addi, sub, sw, lw, beq, bne
        // ---------------------------------------------------------------------

        reset = 1'b1;
        #20;
        reset = 1'b0;

        $readmemb(
            "Programs/countdown10.mem",
            DUT.instruction_memory0.mem_array,
            0, 9
        );

        // Wait for data memory initialization
        wait (DUT.data_clear_busy === 1'b0);

        #500;

        f = $fopen("countdown10-memory_image.txt", "w");

        for (i = 0; i < 11; i = i + 1) begin
            $fwrite(f, "%b\n", DUT.data_memory0.mem_array[i]);
        end

        $fclose(f);

        // ---------------------------------------------------------------------
        // Test 2: ALU Operations
        // Instructions: arithmetic, logical, and store operations
        // ---------------------------------------------------------------------

        reset = 1'b1;
        #20;
        reset = 1'b0;

        $readmemb(
            "Programs/alu_operations.mem",
            DUT.instruction_memory0.mem_array,
            0, 64
        );

        // Wait for data memory initialization
        wait (DUT.data_clear_busy === 1'b0);

        #650;

        f = $fopen("alu_operations-memory_image.txt", "w");

        for (i = 0; i < 22; i = i + 1) begin
            $fwrite(f, "%b\n", DUT.data_memory0.mem_array[i]);
        end

        $fclose(f);

        // ---------------------------------------------------------------------
        // Test 3: Jumping Jacks
        // Instructions: j, jal, jr, jalr
        // ---------------------------------------------------------------------

        reset = 1'b1;
        #20;

        $readmemb(
            "Programs/jumping_jacks.mem",
            DUT.instruction_memory0.mem_array,
            0, 32
        );

        reset = 1'b0;

        // Wait for data memory initialization
        wait (DUT.data_clear_busy === 1'b0);

        // Wait for program completion
        wait (DUT.current_pc == 32);
        #600;

        f = $fopen("jumping_jacks-memory_image.txt", "w");

        $fwrite(f, "%b\n", DUT.data_memory0.mem_array[0]);

        $fclose(f);

        // ---------------------------------------------------------------------
        // End Simulation
        // ---------------------------------------------------------------------

        $finish;

    end

endmodule
