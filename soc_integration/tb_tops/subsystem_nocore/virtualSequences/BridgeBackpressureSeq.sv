`ifndef BRIDGEBACKPRESSURESEQ_INCLUDED_
`define BRIDGEBACKPRESSURESEQ_INCLUDED_

class BridgeBackpressureSeq extends MasterVIPSlaveIPVirtualBaseSeq;
  `uvm_object_utils(BridgeBackpressureSeq)

  Axi4LiteMasterWrite32bitsTransferSeq writeSeq;
  Axi4LiteMasterRead32bitsTransferSeq readSeq;

  extern function new(string name = "BridgeBackpressureSeq");
  extern task body();

endclass : BridgeBackpressureSeq

function BridgeBackpressureSeq::new(string name = "BridgeBackpressureSeq");
  super.new(name);
endfunction : new

task BridgeBackpressureSeq::body();

  super.body();
  begin   // wait for the DUT reset synchronizer to release
    uvm_hdl_data_t t;
    for (int n = 0; n < 250 && !(uvm_hdl_read("SubsystemHdlTop.dut.rst_sync_n", t) && t[0] === 1'b1); n++) #20ns;
    #100ns;
  end

  writeSeq = Axi4LiteMasterWrite32bitsTransferSeq::type_id::create("writeSeq");
  readSeq  = Axi4LiteMasterRead32bitsTransferSeq::type_id::create("readSeq");

  `uvm_info(get_type_name(), "Starting bridge backpressure test", UVM_LOW)

  // Write transaction with delayed BREADY
  if (!writeSeq.randomize() with {
        awaddrSeq == 32'h3000_1000;
        wdataSeq == 32'hA5A5_5A5A;
        wstrbSeq == 4'b1111;
        delayForAwvalidSeq == 0;
        delayForWvalidSeq == 0;
        delayForBreadySeq == 5;
      }) begin
    `uvm_fatal(get_type_name(), "Write sequence randomization failed")
  end

  writeSeq.start(
    p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterWriteSequencer
  );

  `uvm_info(get_type_name(), "Write transaction completed with delayed BREADY", UVM_LOW)

  // Read transaction with delayed RREADY
  if (!readSeq.randomize() with {
        araddrSeq == 32'h3000_1000;
        delayForArvalidSeq == 0;
        delayForRreadySeq == 5;
      }) begin
    `uvm_fatal(get_type_name(), "Read sequence randomization failed")
  end

  readSeq.start(
    p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterReadSequencer
  );

  `uvm_info(get_type_name(), "Read transaction completed with delayed RREADY", UVM_LOW)

endtask : body

`endif
