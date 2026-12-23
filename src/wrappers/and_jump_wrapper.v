`timescale 1ns / 1ps

module and_jump_wrapper (
    input  wire branch,
    input  wire jump,
    output wire do_jump
);

    and_jump u_and_jump (
        .branch  (branch),
        .jump    (jump),
        .do_jump (do_jump)
    );

endmodule
