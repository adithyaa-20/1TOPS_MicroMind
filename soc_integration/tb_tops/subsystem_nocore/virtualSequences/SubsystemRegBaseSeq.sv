`ifndef SUBSYSTEMREGBASESEQ_INCLUDED_
`define SUBSYSTEMREGBASESEQ_INCLUDED_

class SubsystemRegBaseSeq extends uvm_sequence;
  `uvm_object_utils(SubsystemRegBaseSeq)
  `uvm_declare_p_sequencer(MasterVIPSlaveIPVirtualSequencer)

  int unsigned n_pass, n_fail;

  function new(string name = "SubsystemRegBaseSeq");
    super.new(name);
  endfunction

  function void bchk(bit cond, string tag, string msg);
    if (cond) n_pass++;
    else begin
      n_fail++;
      `uvm_error(tag, msg)
    end
  endfunction

  // raw write with explicit strobe; returns the bresp seen on the response port
  task wr32(input bit [31:0] addr_v, input bit [31:0] data_v, input bit [3:0] strb_v, output bit [1:0] rs);
    Axi4LiteMasterWrite32bitsTransferSeq wseq;
    int unsigned c0;
    wseq = Axi4LiteMasterWrite32bitsTransferSeq::type_id::create("regW");
    if (!wseq.randomize() with {
      delayForAwvalidSeq < delayForWvalidSeq;
      awaddrSeq == addr_v;
      wdataSeq  == data_v;
      wstrbSeq  == strb_v;
    })
      `uvm_fatal(get_type_name(), "write randomization failed")
    c0 = SubsystemFieldCoverage::wr_cnt;
    wseq.start(p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterWriteSequencer);
    SubsystemFieldCoverage::wait_wr(c0);
    rs = SubsystemFieldCoverage::last_bresp;
    SubsystemFieldCoverage::sample_wr(addr_v, data_v);
  endtask

  task rd32(input bit [31:0] addr_v, output bit [31:0] data_o, output bit [1:0] rs);
    Axi4LiteMasterRead32bitsTransferSeq rseq;
    int unsigned c0;
    rseq = Axi4LiteMasterRead32bitsTransferSeq::type_id::create("regR");
    if (!rseq.randomize() with { araddrSeq == addr_v; })
      `uvm_fatal(get_type_name(), "read randomization failed")
    c0 = SubsystemFieldCoverage::rd_cnt;
    rseq.start(p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterReadSequencer);
    SubsystemFieldCoverage::wait_rd(c0);
    data_o = SubsystemFieldCoverage::last_rdata;
    rs     = SubsystemFieldCoverage::last_rresp;
  endtask

  // checked helpers: response must be OKAY
  task wrc(input bit [31:0] addr_v, input bit [31:0] data_v);
    bit [1:0] rs;
    wr32(addr_v, data_v, 4'hF, rs);
    bchk(rs == 2'b00, "SEQ_FAIL", $sformatf("write 0x%08h data 0x%08h resp=%0d", addr_v, data_v, rs));
  endtask
  task rdc(input bit [31:0] addr_v, output bit [31:0] data_o);
    bit [1:0] rs;
    rd32(addr_v, data_o, rs);
    bchk(rs == 2'b00, "SEQ_FAIL", $sformatf("read 0x%08h resp=%0d", addr_v, rs));
  endtask
endclass : SubsystemRegBaseSeq

`endif
