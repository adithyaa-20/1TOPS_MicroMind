`ifndef SUBSYSTEMCONCURRENTCHECKSEQ_INCLUDED_
`define SUBSYSTEMCONCURRENTCHECKSEQ_INCLUDED_

// TP-6.2-02 and TP-6.6-05, with data checks.
// Thread A: write GPIO_OUT, read it back, compare (write-readback under traffic).
// Thread B: read CLINT CMP_L0 repeatedly; it must keep its preloaded value.
// Option: +CC_TXNS=<n> (default 200)
class SubsystemConcurrentCheckSeq extends MasterVIPSlaveIPVirtualBaseSeq;
  `uvm_object_utils(SubsystemConcurrentCheckSeq)

  Axi4LiteMasterWrite32bitsTransferSeq wPre, wSeq;
  Axi4LiteMasterRead32bitsTransferSeq  rSeqA, rSeqB;

  int unsigned numTxn = 200;

  extern function new(string name = "SubsystemConcurrentCheckSeq");
  extern task body();
  extern task wr(Axi4LiteMasterWrite32bitsTransferSeq s, bit [31:0] a, bit [31:0] d, int unsigned dl);
  extern task rd(Axi4LiteMasterRead32bitsTransferSeq s, bit [31:0] a, int unsigned dl,
                 output bit [31:0] data, output bit ok);
endclass : SubsystemConcurrentCheckSeq

function SubsystemConcurrentCheckSeq::new(string name = "SubsystemConcurrentCheckSeq");
  super.new(name);
endfunction : new

task SubsystemConcurrentCheckSeq::wr(Axi4LiteMasterWrite32bitsTransferSeq s, bit [31:0] a, bit [31:0] d, int unsigned dl);
  if (!s.randomize() with {
        awaddrSeq == local::a;
        wdataSeq  == local::d;
        wstrbSeq  == 4'b1111;
        delayForAwvalidSeq == local::dl;
        delayForWvalidSeq  == local::dl;
        delayForBreadySeq  == local::dl;
      }) begin
    `uvm_error(get_type_name(), "Write randomization failed")
    return;
  end
  s.start(p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterWriteSequencer);
endtask : wr

task SubsystemConcurrentCheckSeq::rd(Axi4LiteMasterRead32bitsTransferSeq s, bit [31:0] a, int unsigned dl,
                                     output bit [31:0] data, output bit ok);
  ok   = 1'b0;
  data = '0;
  if (!s.randomize() with {
        araddrSeq == local::a;
        delayForArvalidSeq == local::dl;
        delayForRreadySeq  == local::dl;
      }) begin
    `uvm_error(get_type_name(), "Read randomization failed")
    return;
  end
  s.start(p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterReadSequencer);
  data = s.req.rdata;
  ok   = 1'b1;
endtask : rd

task SubsystemConcurrentCheckSeq::body();
  bit [31:0]   addrA, addrB, bVal;
  int unsigned nA, nB, errA, errB;

  super.body();
  begin   // wait for the DUT reset synchronizer to release
    uvm_hdl_data_t t;
    for (int n = 0; n < 250 && !(uvm_hdl_read("SubsystemHdlTop.dut.rst_sync_n", t) && t[0] === 1'b1); n++) #20ns;
    #100ns;
  end

  void'($value$plusargs("CC_TXNS=%d", numTxn));

  addrA = 32'h3000_1180;   // GPIO_OUT
  addrB = 32'h3001_4000;   // CLINT CMP_L0
  bVal  = 32'hA4B4_4547;

  wPre  = Axi4LiteMasterWrite32bitsTransferSeq::type_id::create("wPre");
  wSeq  = Axi4LiteMasterWrite32bitsTransferSeq::type_id::create("wSeq");
  rSeqA = Axi4LiteMasterRead32bitsTransferSeq::type_id::create("rSeqA");
  rSeqB = Axi4LiteMasterRead32bitsTransferSeq::type_id::create("rSeqB");

  `uvm_info(get_type_name(), $sformatf("Starting concurrent data check: %0d iterations per thread", numTxn), UVM_LOW)

  wr(wPre, addrB, bVal, 0);          // preload the neighbour register

  fork
    begin : A_THREAD
      bit [31:0] d, got;
      bit        ok;
      for (int i = 0; i < numTxn; i++) begin
        d = $urandom();
        wr(wSeq, addrA, d, $urandom_range(7, 0));
        rd(rSeqA, addrA, $urandom_range(7, 0), got, ok);
        nA++;
        if (ok && (got !== d)) begin
          errA++;
          if (errA <= 5) `uvm_error(get_type_name(), $sformatf("A write-readback mismatch: wrote 0x%08h read 0x%08h", d, got))
        end
      end
    end
    begin : B_THREAD
      bit [31:0] got;
      bit        ok;
      for (int i = 0; i < numTxn; i++) begin
        rd(rSeqB, addrB, $urandom_range(7, 0), got, ok);
        nB++;
        if (ok && (got !== bVal)) begin
          errB++;
          if (errB <= 5) `uvm_error(get_type_name(), $sformatf("B neighbour changed: expected 0x%08h read 0x%08h", bVal, got))
        end
      end
    end
  join

  wr(wPre, addrA, 32'h0, 0);         // leave both registers cleared
  wr(wPre, addrB, 32'h0, 0);

  `uvm_info(get_type_name(), $sformatf("CC_RESULT: A_readback checks=%0d errors=%0d, B_stability checks=%0d errors=%0d",
                                       nA, errA, nB, errB), UVM_NONE)
endtask : body

`endif
