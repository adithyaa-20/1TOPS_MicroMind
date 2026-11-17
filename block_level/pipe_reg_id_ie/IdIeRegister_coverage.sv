`ifndef IDIEREGISTER_COVERAGE_SV
`define IDIEREGISTER_COVERAGE_SV

class IdIeRegister_coverage extends uvm_subscriber #(IdIeRegister_seq_item);

    `uvm_component_utils(IdIeRegister_coverage)

    IdIeRegister_seq_item item;

    covergroup cg_control @(sample_ev);
        option.per_instance = 1;

        cp_flush: coverpoint item.id_ie_flush;
        cp_stall: coverpoint item.id_ie_stall;
        cp_reg_wr_commit: coverpoint item.reg_wr_commit;   // <-- new

        cx_flush_stall: cross cp_flush, cp_stall;
        // NOTE: a reset x flush/stall cross was intentionally removed here.
        // The driver holds flush/stall at 0 for the entire duration of
        // reset (see IdIeRegister_driver::drive_idle), so a cp_reset==0
        // bin crossed against flush==1/stall==1 can never be hit by
        // construction, and the DUT's `if(!rst_n)` branch ignores flush/
        // stall regardless — that behavior is already exhaustively checked
        // by the a_reset_clears SVA property, not this covergroup.

        // Confirms both cases the commit pulse exists to distinguish:
        // stall=1,commit=0 (multi-cycle op parked here, not yet valid) and
        // stall=0,commit=reg_wr_ie (the one release/pass-through cycle).
        cx_stall_commit: cross cp_stall, cp_reg_wr_commit;   // <-- new

        cp_fw_1: coverpoint item.fw_1_id;   // <-- new
        cp_fw_2: coverpoint item.fw_2_id;   // <-- new
        cx_flush_fw: cross cp_flush, cp_fw_1, cp_fw_2;   // <-- new
    endgroup

    covergroup cg_fields @(sample_ev);
        option.per_instance = 1;

        cp_op_code: coverpoint item.op_code_id {
            bins ops[] = {[0:$]};
        }
        cp_fn_3: coverpoint item.fn_3_id {
            bins fns[] = {[0:$]};
        }
        cp_result_src: coverpoint item.result_src_id {
            bins srcs[] = {[0:$]};
        }
        cp_alu_ctrl: coverpoint item.alu_ctrl_id {
            bins ctrls[] = {[0:$]};
        }
        cp_mem_wr: coverpoint item.mem_wr_id;
        cp_mem_r:  coverpoint item.mem_r_id;
        cp_alu_src: coverpoint item.alu_src_id;
        cp_reg_wr:  coverpoint item.reg_wr_id;

        cx_memwr_memr: cross cp_mem_wr, cp_mem_r {
            // A synchronous load/store unit does not issue simultaneous
            // read+write in a single ID-stage bundle for this pipeline.
            ignore_bins illegal_rw = binsof(cp_mem_wr) intersect {1} &&
                                      binsof(cp_mem_r)  intersect {1};
        }
    endgroup

    covergroup cg_rd_boundary @(sample_ev);
        option.per_instance = 1;

        cp_rd: coverpoint item.rd_id {
            bins zero    = {0};
            bins low     = {[1:15]};
            bins high    = {[16:30]};
            bins max     = {31};
        }
        cp_pc_boundary: coverpoint item.pc_out_id[1:0] {
            bins aligned    = {2'b00};
            bins misaligned = {[2'b01:2'b11]};
        }
    endgroup

    event sample_ev;

    function new(string name = "IdIeRegister_coverage", uvm_component parent = null);
        super.new(name, parent);
        cg_control    = new();
        cg_fields     = new();
        cg_rd_boundary = new();
    endfunction

    function void write(IdIeRegister_seq_item t);
        item = t;
        if (item.rst_n_sampled) begin
            -> sample_ev;
        end
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("COV_SUMMARY", $sformatf("cg_control=%0.2f%%  cg_fields=%0.2f%%  cg_rd_boundary=%0.2f%%",
                  cg_control.get_coverage(), cg_fields.get_coverage(), cg_rd_boundary.get_coverage()),
                  UVM_LOW)
    endfunction

endclass

`endif
