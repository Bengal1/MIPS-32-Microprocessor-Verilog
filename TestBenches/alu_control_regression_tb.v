`timescale 1ns / 1ps

// Regression test for control + sign extension + ALU.
// Checks representative instructions, including immediates whose MSB is 1.
`include "src/control.v"
`include "src/sign_extend.v"
`include "src/ALU.v"


module alu_control_regression_tb;
    reg  [5:0]  opcode;
    reg  [5:0]  funct;
    reg  [31:0] operand_a;
    reg  [31:0] operand_b;
    reg  [15:0] immediate;

    wire DstReg, ALUSrcB, RegWrite, MemtoReg, MemWrite;
    wire Jump, Branch, shamtFlag, JumpReg;
    wire [5:0] ALUOp;
    wire [31:0] sign_extended;
    wire [31:0] alu_immediate;
    wire [31:0] alu_b;
    wire [31:0] result;
    wire carry, zero, sign;

    integer passed, failed;

    control ctrl (
        .Opcode(opcode), .funct(funct),
        .DstReg(DstReg), .ALUSrcB(ALUSrcB), .RegWrite(RegWrite),
        .MemtoReg(MemtoReg), .MemWrite(MemWrite),
        .Jump(Jump), .Branch(Branch), .shamtFlag(shamtFlag),
        .JumpReg(JumpReg), .ALUOp(ALUOp)
    );

    sign_extend ext (
        .src(immediate), .src_extended(sign_extended)
    );

    wire zero_extend = (opcode == 6'b001100) ||
                       (opcode == 6'b001101) ||
                       (opcode == 6'b001110);
    assign alu_immediate = zero_extend ? {16'b0, immediate} : sign_extended;
    assign alu_b = ALUSrcB ? alu_immediate : operand_b;

    ALU alu (
        .operation(ALUOp), .operandA(operand_a), .operandB(alu_b),
        .result(result), .carry(carry), .zero(zero), .sign(sign)
    );

    task check;
        input [8*24-1:0] name;
        input [5:0] test_opcode;
        input [5:0] test_funct;
        input [31:0] test_a;
        input [31:0] test_b;
        input [15:0] test_imm;
        input [31:0] expected_result;
        input expected_srcb;
        input expected_regwrite;
        begin
            opcode = test_opcode;
            funct = test_funct;
            operand_a = test_a;
            operand_b = test_b;
            immediate = test_imm;
            #1;
            if (result !== expected_result ||
                ALUSrcB !== expected_srcb ||
                RegWrite !== expected_regwrite) begin
                $display("FAIL %-24s result=%08h expected=%08h ALUSrcB=%b/%b RegWrite=%b/%b ALUOp=%06b",
                    name, result, expected_result, ALUSrcB, expected_srcb,
                    RegWrite, expected_regwrite, ALUOp);
                failed = failed + 1;
            end else begin
                $display("PASS %-24s result=%08h", name, result);
                passed = passed + 1;
            end
        end
    endtask

    initial begin
        passed = 0;
        failed = 0;
        opcode = 0; funct = 0; operand_a = 0; operand_b = 0; immediate = 0;
        #1;

        // I-type instructions; check sign vs. zero extension.
        check("ADDI negative",  6'b001000, 0, 32'd10, 0, 16'hFFFB, 32'd5,        1, 1);
        check("ADDIU negative", 6'b001001, 0, 32'd5,  0, 16'hFFFF, 32'd4,        1, 1);
        check("ANDI mask",      6'b001100, 0, 32'hFFFFAAAA, 0, 16'hFF00, 32'h0000AA00, 1, 1);
        check("ORI mask",       6'b001101, 0, 32'h000000AA, 0, 16'hFF00, 32'h0000FFAA, 1, 1);
        check("XORI mask",      6'b001110, 0, 32'h000055AA, 0, 16'hFF00, 32'h0000AAAA, 1, 1);
        check("SLTI negative",  6'b001010, 0, 32'hFFFFFFFF, 0, 16'h0001, 32'd1, 1, 1);
        check("SLTI positive",  6'b001010, 0, 32'd5, 0, 16'hFFFF, 32'd0, 1, 1);
        check("SLTIU -1",      6'b001011, 0, 32'd5, 0, 16'hFFFF, 32'd1, 1, 1);
        check("SLTIU equal",    6'b001011, 0, 32'hFFFFFFFF, 0, 16'hFFFF, 32'd0, 1, 1);
        check("LW address",     6'b100011, 0, 32'd20, 0, 16'hFFFC, 32'd16, 1, 1);
        check("SW address",     6'b101011, 0, 32'd20, 0, 16'hFFFC, 32'd16, 1, 0);

        // R-type arithmetic and bitwise operations.
        check("ADD",       0, 6'b100000, 32'd7, 32'd3, 0, 32'd10, 0, 1);
        check("ADDU",      0, 6'b100001, 32'd7, 32'd3, 0, 32'd10, 0, 1);
        check("SUB",       0, 6'b100010, 32'd7, 32'd3, 0, 32'd4,  0, 1);
        check("SUBU",      0, 6'b100011, 32'd3, 32'd7, 0, 32'hFFFFFFFC, 0, 1);
        check("AND",       0, 6'b100100, 32'hAA, 32'hF0, 0, 32'hA0, 0, 1);
        check("OR",        0, 6'b100101, 32'hAA, 32'hF0, 0, 32'hFA, 0, 1);
        check("XOR",       0, 6'b100110, 32'hAA, 32'hF0, 0, 32'h5A, 0, 1);
        check("NOR",       0, 6'b100111, 32'hAA, 32'hF0, 0, 32'hFFFFFF05, 0, 1);
        check("SLT",       0, 6'b101010, 32'hFFFFFFFF, 32'd1, 0, 32'd1, 0, 1);
        check("SLTU",      0, 6'b101011, 32'hFFFFFFFF, 32'd1, 0, 32'd0, 0, 1);

        // Variable shifts: operand A is the value; operand B is the shift amount
        // (the custom ISA convention used by this processor).
        check("SLLV",      0, 6'b000100, 32'd3, 32'd2, 0, 32'd12, 0, 1);
        check("SRLV",      0, 6'b000110, 32'd16, 32'd2, 0, 32'd4, 0, 1);
        check("SRAV",      0, 6'b000111, 32'hFFFFFFF0, 32'd2, 0, 32'hFFFFFFFC, 0, 1);

        // Unsupported function must not write to the register file.
        check("Unsupported R-type", 0, 6'b111111, 32'd1, 32'd2, 0, 32'd0, 0, 0);

        $display("\nSummary: %0d PASS, %0d FAIL", passed, failed);
        if (failed != 0) $fatal(1, "Regression failed");
        $finish;
    end
endmodule
