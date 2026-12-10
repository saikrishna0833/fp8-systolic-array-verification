module pe_assertions (
    input logic       clk,
    input logic       reset,
    input logic [7:0] in_a,
    input logic [7:0] in_b,
    input logic [7:0] out_a,
    input logic [7:0] out_b,
    input logic [7:0] out_c,
    input logic [7:0] mac_next
);

    A_PE_RESET: assert property (
        @(posedge clk)
        reset |=> {out_a, out_b, out_c} === 24'h000000
    ) else $error("%m A_PE_RESET: PE outputs did not clear");

    A_PE_FORWARD_A: assert property (
        @(posedge clk)
        !reset |=> out_a === $past(in_a)
    ) else $error("%m A_PE_FORWARD_A: out_a differs from previous in_a");

    A_PE_FORWARD_B: assert property (
        @(posedge clk)
        !reset |=> out_b === $past(in_b)
    ) else $error("%m A_PE_FORWARD_B: out_b differs from previous in_b");

    A_PE_ACC_UPDATE: assert property (
        @(posedge clk)
        !reset |=> out_c === $past(mac_next)
    ) else $error("%m A_PE_ACC_UPDATE: out_c differs from previous MAC sum");

endmodule

bind processing_element pe_assertions u_pe_assertions (
    .clk      (clk),
    .reset    (reset),
    .in_a     (in_a),
    .in_b     (in_b),
    .out_a    (out_a),
    .out_b    (out_b),
    .out_c    (out_c),
    .mac_next (u_mac.add_mult_out)
);
