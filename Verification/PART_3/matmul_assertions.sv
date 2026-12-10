module matmul_assertions (
    input logic             clk,
    input logic             reset_n,
    input logic             start,
    input logic             done,

    input logic [1:0]       a_enable,
    input logic [1:0][9:0]  a_addr,
    input logic [1:0]       b_enable,
    input logic [1:0][9:0]  b_addr,

    input logic [1:0]       c_enable,
    input logic [1:0][9:0]  c_addr,
    input logic [1:0][31:0] c_data
);

    A_START_REACHES_DONE: assert property (
        @(posedge clk) disable iff (!reset_n)
        $rose(start) |-> ##[1:128] done
    ) else $error("A_START_REACHES_DONE: no completion within 128 clocks");

    A_A_READ_ADDR_KNOWN: assert property (
        @(posedge clk) disable iff (!reset_n)
        (a_enable[0] |-> !$isunknown(a_addr[0])) and
        (a_enable[1] |-> !$isunknown(a_addr[1]))
    ) else $error("A_A_READ_ADDR_KNOWN: unknown address on an A read");

    A_B_READ_ADDR_KNOWN: assert property (
        @(posedge clk) disable iff (!reset_n)
        (b_enable[0] |-> !$isunknown(b_addr[0])) and
        (b_enable[1] |-> !$isunknown(b_addr[1]))
    ) else $error("A_B_READ_ADDR_KNOWN: unknown address on a B read");

    A_C_WRITE_PAYLOAD_KNOWN: assert property (
        @(posedge clk) disable iff (!reset_n)
        (c_enable[0] |-> !$isunknown({c_addr[0], c_data[0]})) and
        (c_enable[1] |-> !$isunknown({c_addr[1], c_data[1]}))
    ) else $error("A_C_WRITE_PAYLOAD_KNOWN: unknown address or data on a C write");
	    initial begin
        if ($test$plusargs("INJECT_C_FAULT")) begin
            wait (reset_n === 1'b1);

            do begin
                @(negedge clk);
            end while (c_enable[0] !== 1'b1);

            $display("FAULT_INJECT: forcing C data unknown for one write cycle");
            force testbench.dut.c_data = 'x;

            @(negedge clk);
            release testbench.dut.c_data;
            $display("FAULT_INJECT: released C data");
        end
    end	

endmodule

bind matrix_multiplication_8x8_apb_part2
    matmul_assertions u_matmul_assertions (
        .clk      (PCLK),
        .reset_n  (PRESETn),
        .start    (start_mat_mul),
        .done     (done_mat_mul),
        .a_enable (a_enable),
        .a_addr   (a_addr),
        .b_enable (b_enable),
        .b_addr   (b_addr),
        .c_enable (c_enable),
        .c_addr   (c_addr),
        .c_data   (c_data)
    );
