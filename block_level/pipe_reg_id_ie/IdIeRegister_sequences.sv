`ifndef IDIEREGISTER_SEQUENCES_SV
`define IDIEREGISTER_SEQUENCES_SV

//==========================================================================
// Base sequence
//==========================================================================
class IdIeRegister_base_seq extends uvm_sequence #(IdIeRegister_seq_item);

    `uvm_object_utils(IdIeRegister_base_seq)

    int unsigned num_items = 50;

    function new(string name = "IdIeRegister_base_seq");
        super.new(name);
    endfunction

    task body();
        repeat (num_items) begin
            IdIeRegister_seq_item req = IdIeRegister_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize())
                `uvm_error("RANDFAIL", "IdIeRegister_seq_item randomize() failed")
            finish_item(req);
        end
    endtask

endclass

//==========================================================================
// Pure random sequence: default flush/stall distribution from the item's
// own dist constraint (mostly normal traffic, occasional flush/stall).
//==========================================================================
class IdIeRegister_random_seq extends IdIeRegister_base_seq;

    `uvm_object_utils(IdIeRegister_random_seq)

    function new(string name = "IdIeRegister_random_seq");
        super.new(name);
    endfunction

endclass

//==========================================================================
// Directed flush sequence: forces id_ie_flush=1 every item, id_ie_stall=0,
// to exercise the bubble-insertion path densely, including flush-on-flush
// back-to-back and flush immediately following reset.
//==========================================================================
class IdIeRegister_flush_seq extends uvm_sequence #(IdIeRegister_seq_item);

    `uvm_object_utils(IdIeRegister_flush_seq)

    int unsigned num_items = 20;

    function new(string name = "IdIeRegister_flush_seq");
        super.new(name);
    endfunction

    task body();
        repeat (num_items) begin
            IdIeRegister_seq_item req = IdIeRegister_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with { id_ie_flush == 1'b1; id_ie_stall == 1'b0; })
                `uvm_error("RANDFAIL", "IdIeRegister_flush_seq randomize() failed")
            finish_item(req);
        end
    endtask

endclass

//==========================================================================
// Directed stall sequence: forces id_ie_stall=1, id_ie_flush=0, to exercise
// the hold-previous-value path for several consecutive cycles.
//==========================================================================
class IdIeRegister_stall_seq extends uvm_sequence #(IdIeRegister_seq_item);

    `uvm_object_utils(IdIeRegister_stall_seq)

    int unsigned num_items = 20;

    function new(string name = "IdIeRegister_stall_seq");
        super.new(name);
    endfunction

    task body();
        repeat (num_items) begin
            IdIeRegister_seq_item req = IdIeRegister_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with { id_ie_stall == 1'b1; id_ie_flush == 1'b0; })
                `uvm_error("RANDFAIL", "IdIeRegister_stall_seq randomize() failed")
            finish_item(req);
        end
    endtask

endclass

//==========================================================================
// Directed flush+stall simultaneous sequence: exercises the priority path
// (flush must win over stall per the DUT's if/else-if ordering).
//==========================================================================
class IdIeRegister_flush_stall_seq extends uvm_sequence #(IdIeRegister_seq_item);

    `uvm_object_utils(IdIeRegister_flush_stall_seq)

    int unsigned num_items = 10;

    function new(string name = "IdIeRegister_flush_stall_seq");
        super.new(name);
    endfunction

    task body();
        repeat (num_items) begin
            IdIeRegister_seq_item req = IdIeRegister_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with { id_ie_flush == 1'b1; id_ie_stall == 1'b1; })
                `uvm_error("RANDFAIL", "IdIeRegister_flush_stall_seq randomize() failed")
            finish_item(req);
        end
    endtask

endclass

//==========================================================================
// rd/pc boundary directed sequence: sweeps rd_id across 0/max and pc_out_id
// across the 4-byte alignment boundary to close the corresponding coverage
// bins deterministically instead of waiting on random hits.
//==========================================================================
class IdIeRegister_rd_pc_boundary_seq extends uvm_sequence #(IdIeRegister_seq_item);

    `uvm_object_utils(IdIeRegister_rd_pc_boundary_seq)

    function new(string name = "IdIeRegister_rd_pc_boundary_seq");
        super.new(name);
    endfunction

    task body();
        bit [4:0] rd_vals[] = '{5'd0, 5'd1, 5'd15, 5'd16, 5'd30, 5'd31};
        bit [1:0] pc_lsb_vals[] = '{2'b00, 2'b01, 2'b10, 2'b11};

        foreach (rd_vals[i]) begin
            foreach (pc_lsb_vals[j]) begin
                IdIeRegister_seq_item req = IdIeRegister_seq_item::type_id::create("req");
                start_item(req);
                if (!req.randomize() with {
                        id_ie_flush == 1'b0;
                        id_ie_stall == 1'b0;
                        rd_id == rd_vals[i];
                        pc_out_id[1:0] == pc_lsb_vals[j];
                    })
                    `uvm_error("RANDFAIL", "IdIeRegister_rd_pc_boundary_seq randomize() failed")
                finish_item(req);
            end
        end
    endtask

endclass

//==========================================================================
// fw_1/fw_2 directed sequence: sweeps all four fw_1_id/fw_2_id combinations
// under each of normal/flush/stall/flush+stall, to close cx_flush_fw
// deterministically instead of waiting on the random dist to hit every
// corner (flush=1 is only ~1/11 of traffic by default, so a fw_1=1,fw_2=0
// bin under flush could take a while to land by chance alone).
//==========================================================================
class IdIeRegister_fw_seq extends uvm_sequence #(IdIeRegister_seq_item);

    `uvm_object_utils(IdIeRegister_fw_seq)

    function new(string name = "IdIeRegister_fw_seq");
        super.new(name);
    endfunction

    task body();
        bit fw_vals[2]    = '{1'b0, 1'b1};
        bit flush_vals[2] = '{1'b0, 1'b1};
        bit stall_vals[2] = '{1'b0, 1'b1};

        foreach (flush_vals[f]) begin
            foreach (stall_vals[s]) begin
                foreach (fw_vals[i]) begin
                    foreach (fw_vals[j]) begin
                        IdIeRegister_seq_item req = IdIeRegister_seq_item::type_id::create("req");
                        start_item(req);
                        if (!req.randomize() with {
                                id_ie_flush == flush_vals[f];
                                id_ie_stall == stall_vals[s];
                                fw_1_id     == fw_vals[i];
                                fw_2_id     == fw_vals[j];
                            })
                            `uvm_error("RANDFAIL", "IdIeRegister_fw_seq randomize() failed")
                        finish_item(req);
                    end
                end
            end
        end
    endtask

endclass

//==========================================================================
// fw_1/fw_2 directed sequence: sweeps all four fw_1_id/fw_2_id combinations
// under each of normal/flush/stall/flush+stall, to close cx_flush_fw
// deterministically instead of waiting on the random dist to hit every
// corner (flush=1 is only ~1/11 of traffic by default, so a fw_1=1,fw_2=0
// bin under flush could take a while to land by chance alone).
//==========================================================================

//==========================================================================
// Regression mix: reset recovery -> random traffic -> flush -> stall ->
// flush+stall -> boundary sweep -> random tail. Used by the top-level
// regression test.
//==========================================================================
class IdIeRegister_regression_seq extends uvm_sequence #(IdIeRegister_seq_item);

    `uvm_object_utils(IdIeRegister_regression_seq)

    function new(string name = "IdIeRegister_regression_seq");
        super.new(name);
    endfunction

    task body();
        IdIeRegister_random_seq        rand_seq;
        IdIeRegister_flush_seq         flush_seq;
        IdIeRegister_stall_seq         stall_seq;
        IdIeRegister_flush_stall_seq   flush_stall_seq;
        IdIeRegister_rd_pc_boundary_seq boundary_seq;
        IdIeRegister_fw_seq            fw_seq;   // <-- new

        rand_seq = IdIeRegister_random_seq::type_id::create("rand_seq");
        rand_seq.num_items = 100;
        rand_seq.start(m_sequencer);

        flush_seq = IdIeRegister_flush_seq::type_id::create("flush_seq");
        flush_seq.start(m_sequencer);

        stall_seq = IdIeRegister_stall_seq::type_id::create("stall_seq");
        stall_seq.start(m_sequencer);

        flush_stall_seq = IdIeRegister_flush_stall_seq::type_id::create("flush_stall_seq");
        flush_stall_seq.start(m_sequencer);

        boundary_seq = IdIeRegister_rd_pc_boundary_seq::type_id::create("boundary_seq");
        boundary_seq.start(m_sequencer);

        fw_seq = IdIeRegister_fw_seq::type_id::create("fw_seq");   // <-- new
        fw_seq.start(m_sequencer);                                  // <-- new

        rand_seq = IdIeRegister_random_seq::type_id::create("rand_seq_tail");
        rand_seq.num_items = 100;
        rand_seq.start(m_sequencer);
    endtask

endclass

`endif
