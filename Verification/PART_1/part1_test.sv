`include "uvm_macros.svh"

package part1_test_pkg;
    import uvm_pkg::*;
    import apb_master_pkg::*;

    class part1_sequence extends uvm_sequence #(apb_master_seq_item);
        `uvm_object_utils(part1_sequence)

        localparam bit [9:0] CONTROL_ADDR  = 10'h00;
        localparam bit [9:0] DONE_ADDR     = 10'h02;
        localparam bit [9:0] MAT_A_ADDR    = 10'h04;
        localparam bit [9:0] MAT_B_ADDR    = 10'h06;
        localparam bit [9:0] MAT_C_ADDR    = 10'h08;
        localparam bit [9:0] STRIDE_A_ADDR = 10'h0A;
        localparam bit [9:0] STRIDE_B_ADDR = 10'h0C;
        localparam bit [9:0] STRIDE_C_ADDR = 10'h0E;
        localparam int MAX_POLLS = 1024;

        function new(string name = "part1_sequence");
            super.new(name);
        endfunction

        task write_reg(bit [9:0] addr, bit [15:0] data);
            apb_master_seq_item item;

            item = apb_master_seq_item::type_id::create("write_item");
            start_item(item);
            item.apb_tr = apb_master_seq_item::WRITE;
            item.addr   = addr;
            item.data   = data;
            item.delay  = 1;
            finish_item(item);

            `uvm_info("APB_WRITE",
                      $sformatf("addr=0x%03h data=0x%04h", addr, data),
                      UVM_MEDIUM)
        endtask

        task read_reg(input bit [9:0] addr, output logic [15:0] data);
            apb_master_seq_item item;

            item = apb_master_seq_item::type_id::create("read_item");
            start_item(item);
            item.apb_tr = apb_master_seq_item::READ;
            item.addr   = addr;
            item.data   = 'x;
            item.delay  = 1;
            finish_item(item);
            data = item.data[15:0];

            `uvm_info("APB_READ",
                      $sformatf("addr=0x%03h data=0x%04h", addr, data),
                      UVM_MEDIUM)
        endtask

        task body();
            logic [15:0] status;

            write_reg(MAT_A_ADDR,    16'h0000);
            write_reg(MAT_B_ADDR,    16'h0040);
            write_reg(MAT_C_ADDR,    16'h0080);
            write_reg(STRIDE_A_ADDR, 16'd8);
            write_reg(STRIDE_B_ADDR, 16'd8);
            write_reg(STRIDE_C_ADDR, 16'd8);
            write_reg(CONTROL_ADDR,  16'h0001);

            repeat (MAX_POLLS) begin
                read_reg(DONE_ADDR, status);
                if (status[15] === 1'b1) begin
                    `uvm_info("PART1", "DONE bit asserted", UVM_LOW)
                    return;
                end
            end

            `uvm_fatal("PART1", $sformatf(
                "DONE bit did not assert after %0d reads", MAX_POLLS
            ))
        endtask
    endclass

    class part1_env extends uvm_env;
        `uvm_component_utils(part1_env)

        apb_master_agent master_agent;

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            master_agent = apb_master_agent::type_id::create(
                "master_agent", this
            );
        endfunction
    endclass

    class part1_test extends uvm_test;
        `uvm_component_utils(part1_test)

        part1_env env;
        apb_master_config master_cfg;

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);

            master_cfg = apb_master_config::type_id::create("master_cfg");
            uvm_config_db#(apb_master_config)::set(
                null, "", "apb_master_config", master_cfg
            );

            env = part1_env::type_id::create("env", this);
        endfunction

        function void end_of_elaboration_phase(uvm_phase phase);
            super.end_of_elaboration_phase(phase);
            uvm_top.print_topology();
        endfunction

        task run_phase(uvm_phase phase);
            part1_sequence seq;

            phase.raise_objection(this);
	    `uvm_info("PART1_DEBUG", "Starting the APB sequence", UVM_HIGH)
            seq = part1_sequence::type_id::create("seq");
            seq.start(env.master_agent.m_sequencer);
            phase.drop_objection(this);
        endtask
    endclass
endpackage
