`timescale 1ns / 1ps

module zeroFlag_wrapper (
    input  wire branch,
    input  wire zero,
    output wire zeroFlag
);

    zeroFlag u_zeroFlag (
        .branch   (branch),
        .zero     (zero),
        .zeroFlag (zeroFlag)
    );

endmodule
