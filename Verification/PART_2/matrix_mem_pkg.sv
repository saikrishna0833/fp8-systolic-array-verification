`include "uvm_macros.svh"

package matrix_mem_pkg;
    import uvm_pkg::*;

    typedef enum {MEM_READ, MEM_WRITE} matrix_mem_mode_t;

    class matrix_mem_model extends uvm_object;
        `uvm_object_utils(matrix_mem_model)

        logic [31:0] words [2][1024];
        bit written [2][1024];

        function new(string name = "matrix_mem_model");
            super.new(name);
        endfunction
    endclass

    class matrix_mem_item extends uvm_sequence_item;
        `uvm_object_utils(matrix_mem_item)

        logic [1:0]       enable;
        logic [1:0][9:0]  addr;
        logic [1:0][31:0] data;

        function new(string name = "matrix_mem_item");
            super.new(name);
        endfunction
    endclass

    class matrix_mem_sequence extends uvm_sequence #(matrix_mem_item);
        `uvm_object_utils(matrix_mem_sequence)

        function new(string name = "matrix_mem_sequence");
            super.new(name);
        endfunction

        task body();
            matrix_mem_item item;

            forever begin
                item = matrix_mem_item::type_id::create("item");
                start_item(item);
                finish_item(item);
            end
        endtask
    endclass

    class matrix_mem_driver extends uvm_driver #(matrix_mem_item);
        `uvm_component_utils(matrix_mem_driver)

        virtual matrix_mem_if vif;
        matrix_mem_model mem;
        matrix_mem_mode_t mode;

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);

            if (!uvm_config_db#(virtual matrix_mem_if)::get(
                    this, "", "mem_vif", vif))
                `uvm_fatal("MEM_VIF", "Missing memory virtual interface")
        endfunction

                task run_phase(uvm_phase phase);
            matrix_mem_item item;

            forever begin
                seq_item_port.get_next_item(item);

                do begin
                    @(posedge vif.clk);
                end while (vif.reset !== 1'b0 ||
                            (|vif.enable) !== 1'b1);

                item.enable = vif.enable;
                item.addr   = vif.addr;

                for (int bank = 0; bank < 2; bank++) begin
                    if (item.enable[bank] !== 1'b1)
                        continue;

                    if ($isunknown(item.addr[bank]))
                        `uvm_fatal("MEM_ADDR", $sformatf(
                            "Bank %0d has an unknown address", bank
                        ))

                    if (mode == MEM_READ) begin
                        item.data[bank] = mem.words[bank][item.addr[bank]];
                        vif.data[bank] <= item.data[bank];
                    end else begin
                        item.data[bank] = vif.data[bank];
                        mem.words[bank][item.addr[bank]] = item.data[bank];
                        mem.written[bank][item.addr[bank]] = 1'b1;
                    end

                    `uvm_info("MEM_XFER", $sformatf(
                        "mode=%s bank=%0d addr=0x%03h data=0x%08h",
                        mode.name(), bank, item.addr[bank], item.data[bank]
                    ), UVM_LOW)
                end

                seq_item_port.item_done();
            end
        endtask
    endclass

    class matrix_mem_agent extends uvm_agent;
        `uvm_component_utils(matrix_mem_agent)

        uvm_sequencer #(matrix_mem_item) sequencer;
        matrix_mem_driver driver;
        matrix_mem_model mem;
        matrix_mem_mode_t mode;

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);

            if (!uvm_config_db#(matrix_mem_mode_t)::get(
                    this, "", "mode", mode))
                `uvm_fatal("MEM_MODE", "Missing memory agent mode")

            mem = matrix_mem_model::type_id::create("mem");
            sequencer = new("sequencer", this);
            driver = matrix_mem_driver::type_id::create("driver", this);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            driver.mem = mem;
            driver.mode = mode;
            driver.seq_item_port.connect(sequencer.seq_item_export);
        endfunction
    endclass
endpackage
