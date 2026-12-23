`timescale 1ns / 1ps

module nZeroFlag_wrapper (
    input  wire branch,
    input  wire nZero,
    output wire nZeroFlag
);

    nZeroFlag u_nZeroFlag (
        .branch    (branch),
        .nZero     (nZero),
        .nZeroFlag (nZeroFlag)
    );

endmodule
