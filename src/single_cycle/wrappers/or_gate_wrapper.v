`timescale 1ns / 1ps

module or_gate_wrapper (
    input  wire zero,
    input  wire nZero,
    input  wire jump,
    output wire pcUpdate
);

    or_gate u_or_gate (
        .zero     (zero),
        .nZero    (nZero),
        .jump     (jump),
        .pcUpdate (pcUpdate)
    );

endmodule
