module matmul_8x8 (
    input logic clk,
    input logic reset,
    input logic pe_reset,
    input logic start_mat_mul,

    output logic done_mat_mul,
    input logic [`AWIDTH-1:0] address_mat_a,
    input logic [`AWIDTH-1:0] address_mat_b,
    input logic [`AWIDTH-1:0] address_mat_c,
    input logic [`ADDR_STRIDE_WIDTH-1:0] address_stride_a,
    input logic [`ADDR_STRIDE_WIDTH-1:0] address_stride_b,
    input logic [`ADDR_STRIDE_WIDTH-1:0] address_stride_c,
    input logic [`MAT_MUL_SIZE*`DWIDTH-1:0] a_data_top,
    input logic [`MAT_MUL_SIZE*`DWIDTH-1:0] a_data_bottom,
    input logic [`MAT_MUL_SIZE*`DWIDTH-1:0] b_data_left,
    input logic [`MAT_MUL_SIZE*`DWIDTH-1:0] b_data_right,
    output logic a_mem_access_top,
    output logic a_mem_access_bottom,
    output logic b_mem_access_left,
    output logic b_mem_access_right,
    output logic [`MAT_MUL_SIZE*`DWIDTH-1:0] c_data_left,
    output logic [`MAT_MUL_SIZE*`DWIDTH-1:0] c_data_right,

    output logic [`AWIDTH-1:0] a_addr_top,
    output logic [`AWIDTH-1:0] a_addr_bottom,
    output logic [`AWIDTH-1:0] b_addr_left,
    output logic [`AWIDTH-1:0] b_addr_right,
    output logic [`AWIDTH-1:0] c_addr_left,
    output logic [`AWIDTH-1:0] c_addr_right,
    output logic c_data_available_left,
    output logic c_data_available_right,
    output logic [`FWIDTH-1:0] flags
);
 
    logic [`MAT_MUL_SIZE*`DWIDTH-1:0] a_00_to_10;
    logic [`MAT_MUL_SIZE*`DWIDTH-1:0] a_01_to_11;
    logic [`MAT_MUL_SIZE*`DWIDTH-1:0] b_00_to_01;
    logic [`MAT_MUL_SIZE*`DWIDTH-1:0] b_10_to_11;
    logic [`MAT_MUL_SIZE*`DWIDTH-1:0] c_00_out;
    logic [`MAT_MUL_SIZE*`DWIDTH-1:0] c_01_out;
    logic [`MAT_MUL_SIZE*`DWIDTH-1:0] c_10_out;
    logic [`MAT_MUL_SIZE*`DWIDTH-1:0] c_11_out;
    logic [`MAT_MUL_SIZE*`DWIDTH-1:0] a_10_unused;
    logic [`MAT_MUL_SIZE*`DWIDTH-1:0] a_11_unused;
    logic [`MAT_MUL_SIZE*`DWIDTH-1:0] b_01_unused;
    logic [`MAT_MUL_SIZE*`DWIDTH-1:0] b_11_unused;
    logic [`AWIDTH-1:0] a_addr_01_unused;
    logic [`AWIDTH-1:0] a_addr_10_unused;
    logic [`AWIDTH-1:0] a_addr_11_unused;
    logic [`AWIDTH-1:0] b_addr_01_unused;
    logic [`AWIDTH-1:0] b_addr_10_unused;
    logic [`AWIDTH-1:0] b_addr_11_unused;

    logic [`AWIDTH-1:0] c_addr_00_unused;
    logic [`AWIDTH-1:0] c_addr_10_unused;
    logic c_avail_00;
    logic c_avail_01;
    logic c_avail_10;
    logic c_avail_11;
    logic done_00;
    logic done_01;
    logic done_10;
    logic done_11;
    logic [`FWIDTH-1:0] flags_00;
    logic [`FWIDTH-1:0] flags_01;
    logic [`FWIDTH-1:0] flags_10;
    logic [`FWIDTH-1:0] flags_11;
    matmul_4x4_systolic block_00 (
        .clk(clk),
        .reset(reset),
       .pe_reset(pe_reset),
        .start_mat_mul(start_mat_mul),
        .done_mat_mul(done_00),
        .address_mat_a(address_mat_a),
        .address_mat_b(address_mat_b),
        .address_mat_c(address_mat_c),
        .address_stride_a(address_stride_a),
        .address_stride_b(address_stride_b),
        .address_stride_c(address_stride_c),
	.a_mem_access(a_mem_access_top),
	.b_mem_access(b_mem_access_left),
        .a_data(a_data_top),
        .b_data(b_data_left),
        .a_data_in('0),
        .b_data_in('0),
        .c_data_in('0),
        .c_data_out(c_00_out),
        .a_data_out(a_00_to_10),
        .b_data_out(b_00_to_01),
        .a_addr(a_addr_top),
        .b_addr(b_addr_left),
        .c_addr(c_addr_00_unused),
        .c_data_available(c_avail_00),
        .validity_mask_a_rows(4'b1111),
        .validity_mask_a_cols_b_rows(4'b1111),
        .validity_mask_b_cols(4'b1111),
        .final_mat_mul_size(8'd8),
        .a_loc(8'd0),
        .b_loc(8'd0),
        .flags(flags_00)
    );
    matmul_4x4_systolic block_01 (
        .clk(clk),
        .reset(reset),
        .pe_reset(pe_reset),
        .start_mat_mul(start_mat_mul),
        .done_mat_mul(done_01),
        .address_mat_a(address_mat_a),
        .address_mat_b(address_mat_b),
        .address_mat_c(address_mat_c),
        .address_stride_a(address_stride_a),
        .address_stride_b(address_stride_b),
        .address_stride_c(address_stride_c),
	.a_mem_access(a_mem_access_bottom),
	.b_mem_access(),
        .a_data(a_data_bottom),
        .b_data(b_data_right),
        .a_data_in('0),
        .b_data_in(b_00_to_01),
        .c_data_in(c_00_out),
        .c_data_out(c_01_out),
        .a_data_out(a_01_to_11),
        .b_data_out(b_01_unused),
        .a_addr(a_addr_bottom),
        .b_addr(b_addr_01_unused),
        .c_addr(c_addr_right),
        .c_data_available(c_avail_01),
        .validity_mask_a_rows(4'b1111),
        .validity_mask_a_cols_b_rows(4'b1111),
        .validity_mask_b_cols(4'b1111),
        .final_mat_mul_size(8'd8),
        .a_loc(8'd1),
        .b_loc(8'd0),
        .flags(flags_01)
    );
    matmul_4x4_systolic block_10 (

        .clk(clk),
        .reset(reset),
        .pe_reset(pe_reset),
        .start_mat_mul(start_mat_mul),
        .done_mat_mul(done_10),
        .address_mat_a(address_mat_a),
        .address_mat_b(address_mat_b),
        .address_mat_c(address_mat_c),
        .address_stride_a(address_stride_a),
        .address_stride_b(address_stride_b),
        .address_stride_c(address_stride_c),
	.a_mem_access(),
	.b_mem_access(b_mem_access_right),
        .a_data(a_data_bottom),
        .b_data(b_data_right),
        .a_data_in(a_00_to_10),
        .b_data_in('0),
        .c_data_in('0),
        .c_data_out(c_10_out),
        .a_data_out(a_10_unused),
        .b_data_out(b_10_to_11),
        .a_addr(a_addr_10_unused),
        .b_addr(b_addr_right),
        .c_addr(c_addr_10_unused),
       .c_data_available(c_avail_10),
        .validity_mask_a_rows(4'b1111),
        .validity_mask_a_cols_b_rows(4'b1111),
        .validity_mask_b_cols(4'b1111),
        .final_mat_mul_size(8'd8),
        .a_loc(8'd0),
        .b_loc(8'd1),
        .flags(flags_10)
    );
    matmul_4x4_systolic block_11 (
        .clk(clk),
        .reset(reset),
        .pe_reset(pe_reset),
        .start_mat_mul(start_mat_mul),
        .done_mat_mul(done_11),
        .address_mat_a(address_mat_a),
        .address_mat_b(address_mat_b),
        .address_mat_c(address_mat_c),
        .address_stride_a(address_stride_a),
        .address_stride_b(address_stride_b),
        .address_stride_c(address_stride_c),
	.a_mem_access(),
	.b_mem_access(),
        .a_data(a_data_bottom),
        .b_data(b_data_right),
        .a_data_in(a_01_to_11),
        .b_data_in(b_10_to_11),
        .c_data_in(c_10_out),
        .c_data_out(c_11_out),
        .a_data_out(a_11_unused),
        .b_data_out(b_11_unused),
        .a_addr(a_addr_11_unused),
        .b_addr(b_addr_11_unused),
        .c_addr(c_addr_left),
        .c_data_available(c_avail_11),
        .validity_mask_a_rows(4'b1111),
        .validity_mask_a_cols_b_rows(4'b1111),
        .validity_mask_b_cols(4'b1111),
        .final_mat_mul_size(8'd8),
        .a_loc(8'd1),
        .b_loc(8'd1),
        .flags(flags_11)
    );
    assign c_data_right = c_01_out;
    assign c_data_left  = c_11_out;
    assign c_data_available_right = c_avail_01;
    assign c_data_available_left  = c_avail_11;
    always_comb begin
        flags =flags_00 |flags_01 |flags_10 |flags_11;
    end

    logic [7:0] wrapper_clk_cnt;
    always_ff @(posedge clk) begin
        if (reset || !start_mat_mul) begin
            wrapper_clk_cnt <= 8'd0;
            done_mat_mul    <= 1'b0;
        end
        else begin
            if (wrapper_clk_cnt < 8'd40)
                wrapper_clk_cnt <= wrapper_clk_cnt + 1'b1;
            if (wrapper_clk_cnt == 8'd38)

                done_mat_mul <= 1'b1;
           else
                done_mat_mul <= 1'b0;
        end
    end
endmodule

