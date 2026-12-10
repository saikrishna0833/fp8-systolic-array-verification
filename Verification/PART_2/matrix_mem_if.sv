interface matrix_mem_if(input logic clk,input logic reset);
	logic [1:0][9:0] addr;
	logic [1:0][31:0] data;
	logic [1:0] enable;
endinterface
