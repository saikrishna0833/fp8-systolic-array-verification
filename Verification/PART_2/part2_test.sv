`include "uvm_macros.svh"

package part2_test_pkg;
    import uvm_pkg::*;
    import apb_master_pkg::*;
    import part1_test_pkg::*;
    import matrix_mem_pkg::*;
	localparam logic [7:0] FP8_SUM [0:8] = '{
    8'h00, 8'h30, 8'h40, 8'h48, 8'h50,
    8'h54, 8'h58, 8'h5C, 8'h60
};

    class part2_env extends uvm_env;
        `uvm_component_utils(part2_env)

        apb_master_agent master_agent;
        matrix_mem_agent agent_a;
        matrix_mem_agent agent_b;
        matrix_mem_agent agent_c;

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);

            uvm_config_db#(matrix_mem_mode_t)::set(
                this, "agent_a", "mode", MEM_READ
            );
            uvm_config_db#(matrix_mem_mode_t)::set(
                this, "agent_b", "mode", MEM_READ
            );
            uvm_config_db#(matrix_mem_mode_t)::set(
                this, "agent_c", "mode", MEM_WRITE
            );

            master_agent = apb_master_agent::type_id::create(
                "master_agent", this
            );
            agent_a = matrix_mem_agent::type_id::create("agent_a", this);
            agent_b = matrix_mem_agent::type_id::create("agent_b", this);
            agent_c = matrix_mem_agent::type_id::create("agent_c", this);
        endfunction
    endclass

    class part2_test extends uvm_test;
        `uvm_component_utils(part2_test)

        // Match the register values programmed by part1_sequence.
        localparam int SIZE   = 8;
        localparam int LANES  = 4;
        localparam int A_BASE = 'h000;
        localparam int B_BASE = 'h040;
        localparam int C_BASE = 'h080;
        localparam int STRIDE = 8;

        part2_env env;
        apb_master_config master_cfg;

        int unsigned matrix_a [SIZE][SIZE];
        int unsigned matrix_b [SIZE][SIZE];
        int unsigned expected_c [SIZE][SIZE];

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);

            master_cfg = apb_master_config::type_id::create("master_cfg");
            uvm_config_db#(apb_master_config)::set(
                null, "", "apb_master_config", master_cfg
            );

            env = part2_env::type_id::create("env", this);

             foreach (matrix_a[row, col]) begin
		    matrix_a[row][col] = $urandom_range(1, 0);
		    matrix_b[row][col] = $urandom_range(1, 0);
		end

            foreach (expected_c[row, col]) begin
                expected_c[row][col] = 0;
                for (int k = 0; k < SIZE; k++)
                    expected_c[row][col] +=
                        matrix_a[row][k] * matrix_b[k][col];
            end
        endfunction

        task configure_phase(uvm_phase phase);
            super.configure_phase(phase);

            for (int bank = 0; bank < 2; bank++) begin
                for (int k = 0; k < SIZE; k++) begin
                    for (int lane = 0; lane < LANES; lane++) begin
                        env.agent_a.mem.words[bank][A_BASE + k * STRIDE]
                            [8 * lane +: 8] =
                                matrix_a[bank * LANES + lane][k] ? 8'h30 : 8'h00;

                        env.agent_b.mem.words[bank][B_BASE + k * STRIDE]
                            [8 * lane +: 8] =
                                matrix_b[k][bank * LANES + lane] ? 8'h30 : 8'h00;
                    end
                end
            end
        endtask

                function void check_matrix_c();
            int addr;
            int row;
            int col;
            int mismatches;
            logic [7:0] actual;
            logic [7:0] expected_fp;

            mismatches = 0;

            for (int bank = 0; bank < 2; bank++) begin
                for (int word_idx = 0; word_idx < SIZE; word_idx++) begin
                    addr = C_BASE + (2 + word_idx) * STRIDE;
                    col = (1 - bank) * LANES + (word_idx % LANES);

                    if (!env.agent_c.mem.written[bank][addr]) begin
                        mismatches += LANES;
                        `uvm_error("C_MISSING", $sformatf(
                            "No C write at bank=%0d addr=0x%03h col=%0d",
                            bank, addr, col
                        ))
                        continue;
                    end

                    for (int lane = 0; lane < LANES; lane++) begin
                        row = (word_idx < LANES ? LANES : 0) + lane;
                        actual = env.agent_c.mem.words[bank][addr]
                                                     [8 * lane +: 8];
                       expected_fp = FP8_SUM[expected_c[row][col]];

                        if (actual !== expected_fp) begin
                            mismatches++;
                            `uvm_error("C_MISMATCH", $sformatf(
                                "C[%0d][%0d] bank=%0d addr=0x%03h expected=0x%02h actual=0x%02h",
                                row, col, bank, addr, expected_fp, actual
                            ))
                        end
                    end
                end
            end

            if (mismatches == 0)
                `uvm_info("PART2_PASS", "All 64 matrix C elements matched",
                          UVM_LOW)
        endfunction

        // Use the main phase so the memory preload in configure_phase
        // completes before any APB transactions begin.
        task main_phase(uvm_phase phase);
            matrix_mem_sequence seq_a;
            matrix_mem_sequence seq_b;
            matrix_mem_sequence seq_c;
            part1_sequence apb_seq;

            phase.raise_objection(this);

            seq_a = matrix_mem_sequence::type_id::create("seq_a");
            seq_b = matrix_mem_sequence::type_id::create("seq_b");
            seq_c = matrix_mem_sequence::type_id::create("seq_c");
            apb_seq = part1_sequence::type_id::create("apb_seq");

            fork
                seq_a.start(env.agent_a.sequencer);
                seq_b.start(env.agent_b.sequencer);
                seq_c.start(env.agent_c.sequencer);
            join_none

            // Allow the forked sequences to start before APB START.
            #1ns;
            apb_seq.start(env.master_agent.m_sequencer);
            check_matrix_c();

            seq_a.kill();
            seq_b.kill();
            seq_c.kill();
            phase.drop_objection(this);
        endtask
    endclass
endpackage
