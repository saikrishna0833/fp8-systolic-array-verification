
module apb_verilator_tb;

    timeunit 1ns;

    timeprecision 1ps;



    bit pclk = 0;

    bit preset_n = 0;

    bit psel = 0, penable = 0, pwrite = 0;

    bit core_done = 0;

    logic [9:0] paddr = '0;

    logic [15:0] pwdata = '0;

    logic [15:0] prdata;

    logic pready, start;



    always #5 pclk = ~pclk;



    apb_slave #(

        .ADDR_WIDTH(10), .MAT_ADDR_WIDTH(10),

        .STRIDE_WIDTH(8), .FLAGS_WIDTH(4)

    ) dut (

        .PCLK(pclk), .PRESETn(preset_n),

        .PSEL(psel), .PENABLE(penable), .PWRITE(pwrite),

        .PADDR(paddr), .PWDATA(pwdata), .PRDATA(prdata), .PREADY(pready),

        .start(start), .pe_reset(), .done(core_done), .flags(4'b0),

        .address_mat_a(), .address_mat_b(), .address_mat_c(),

        .address_stride_a(), .address_stride_b(), .address_stride_c()

    );



    task automatic apb_transfer(

        input bit write_en,

        input logic [9:0] addr,

        input logic [15:0] data,

        output logic [15:0] result

    );

        @(negedge pclk);

        psel = 1;

        penable = 0;

        pwrite = write_en;

        paddr = addr;

        pwdata = data;



        @(negedge pclk);

        penable = 1;



        do begin

            @(posedge pclk);

        end while (pready !== 1'b1);

        result = prdata;



        @(negedge pclk);

        psel = 0;

        penable = 0;

    endtask



    initial begin

        logic [15:0] result;



        $dumpfile("apb_verilator.vcd");

        $dumpvars(0, apb_verilator_tb);



        repeat (3) @(negedge pclk);

        preset_n = 1;



        apb_transfer(1, 10'h004, 16'h0040, result);

        apb_transfer(0, 10'h004, 16'h0000, result);

        if (result !== 16'h0040)

            $fatal(1, "MAT_A readback failed: 0x%04h", result);



        apb_transfer(1, 10'h000, 16'h0001, result);

        wait (start === 1'b1);

        repeat (3) @(negedge pclk);

        core_done = 1;

        @(negedge pclk);

        core_done = 0;



        apb_transfer(0, 10'h002, 16'h0000, result);

        if (result !== 16'h8000)

            $fatal(1, "DONE readback failed: 0x%04h", result);



        $display("VERILATOR PASS: MAT_A readback=0x0040, DONE=0x%04h", result);

        $finish;

    end



    initial begin

        #2000;

        $fatal(1, "APB smoke test timed out");

    end

endmodule

