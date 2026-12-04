
`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Design Name : MIPS 32-bit
// Module Name : sign_extend
//
// Description : Extends a 16-bit value to 32 bits by replicating
//               the sign bit (MSB).
//
// Inputs      : src          - 16-bit input value
//
// Outputs     : src_extended - 32-bit sign-extended value
//
// Dependencies: None
// Author      : Or Ben-Gal
//////////////////////////////////////////////////////////////////////////////////

module sign_extend (
    input  wire [15:0] src,

    output wire [31:0] src_extended
);

// --- Sign Extension ---
assign src_extended = {{16{src[15]}}, src};

endmodule
