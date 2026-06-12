`ifndef RESULTMUX_SEQ_SV
`define RESULTMUX_SEQ_SV


// ──────────────────────────────────────────────
// 1. Random sequence (main coverage driver)
// ──────────────────────────────────────────────
class ResultMux_random_seq extends uvm_sequence #(ResultMux_seq_item);
    `uvm_object_utils(ResultMux_random_seq)

    int unsigned num_transactions = 200;

    function new(string name = "ResultMux_random_seq");
        super.new(name);
    endfunction

    task body();
        ResultMux_seq_item item;
        repeat (num_transactions) begin
            item = ResultMux_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize())
                `uvm_fatal("RAND_FAIL", "ResultMux_random_seq: randomize failed")
            finish_item(item);
        end
    endtask
endclass

// ──────────────────────────────────────────────
// 2. Directed: exercise every result_src bin
//    with boundary input values (0x0 and 0xFFFFFFFF)
// ──────────────────────────────────────────────
class ResultMux_directed_seq extends uvm_sequence #(ResultMux_seq_item);
    `uvm_object_utils(ResultMux_directed_seq)

    function new(string name = "ResultMux_directed_seq");
        super.new(name);
    endfunction

    // Drive one transaction with fixed src and a chosen data value
    task drive_one(logic [2:0] src, logic [31:0] data_val);
        ResultMux_seq_item item = ResultMux_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize())
            `uvm_fatal("RAND_FAIL", "ResultMux_directed_seq: randomize failed")
        item.result_src_ie = src;
        // Route data_val into the relevant port; others stay random
        case (src)
            `RESULT_ALU      : item.alu_result  = data_val;
            `RESULT_MEM      : item.rd_mem      = data_val;
            `RESULT_NEXT_ADDR: item.pc_next     = data_val;
            `RESULT_TARGET   : item.pc_target   = data_val;
            `RESULT_IMM_EX   : item.imm_ex      = data_val;
            `RESULT_MD       : item.md_result   = data_val;
            `RESULT_CSR      : item.csr_rdata   = data_val;
            default: ; // default case – data_val not used
        endcase
        finish_item(item);
    endtask

    task body();
        logic [2:0] srcs [8] = '{
            `RESULT_ALU, `RESULT_MEM, `RESULT_NEXT_ADDR, `RESULT_TARGET,
            `RESULT_IMM_EX, `RESULT_MD, `RESULT_CSR, 3'b111
        };
        logic [31:0] corners [2] = '{32'h0000_0000, 32'hFFFF_FFFF};

        foreach (srcs[i])
            foreach (corners[j])
                drive_one(srcs[i], corners[j]);
    endtask
endclass

// ──────────────────────────────────────────────
// 3. Default-case sequence (result_src = 3'b111)
// ──────────────────────────────────────────────
class ResultMux_default_seq extends uvm_sequence #(ResultMux_seq_item);
    `uvm_object_utils(ResultMux_default_seq)

    function new(string name = "ResultMux_default_seq");
        super.new(name);
    endfunction

    task body();
        ResultMux_seq_item item;
        repeat (10) begin
            item = ResultMux_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with { result_src_ie == 3'b111; })
                `uvm_fatal("RAND_FAIL", "ResultMux_default_seq: randomize failed")
            finish_item(item);
        end
    endtask
endclass

`endif
