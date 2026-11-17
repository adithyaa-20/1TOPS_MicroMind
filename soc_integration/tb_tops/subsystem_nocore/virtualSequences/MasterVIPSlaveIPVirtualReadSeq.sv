`ifndef MASTERVIPSLAVEIPVIRTUALREADSEQ_INCLUDED_
`define MASTERVIPSLAVEIPVIRTUALREADSEQ_INCLUDED_

class MasterVIPSlaveIPVirtualReadSeq extends MasterVIPSlaveIPVirtualBaseSeq;
  `uvm_object_utils(MasterVIPSlaveIPVirtualReadSeq)

  Axi4LiteMasterRead32bitsTransferSeq axi4LiteMasterRead32bitsTransferSeq;
  extern function new(string name = "MasterVIPSlaveIPVirtualReadSeq");
  extern task body();
endclass : MasterVIPSlaveIPVirtualReadSeq

function MasterVIPSlaveIPVirtualReadSeq::new(string name = "MasterVIPSlaveIPVirtualReadSeq");
  super.new(name);
endfunction : new

task MasterVIPSlaveIPVirtualReadSeq::body();
  axi4LiteMasterRead32bitsTransferSeq = Axi4LiteMasterRead32bitsTransferSeq::type_id::create("axi4LiteMasterRead32bitsTransferSeq");
  `uvm_info(get_type_name(), $sformatf("Insdie Body Seq start MasterVIPSlaveIPVirtualReadSeq"), UVM_NONE);

  // Constrained to the seven real, mapped peripheral windows only
  // (subsystem_addr_map_pkg.sv), NOT the full bridge range — avoids the
  // known unmapped gap (0x3000_6000-0x3000_FFFF, between PLIC's end
  // and CLINT's start) where a write test found the DUT returns
  // bresp=OKAY instead of an error response. Flagged separately for
  // the address-decode / negative-testing step.
  if(!axi4LiteMasterRead32bitsTransferSeq.randomize() with {araddrSeq inside {[32'h3000_0000:32'h3000_0FFF],   // UART
                                                                               [32'h3000_1000:32'h3000_1FFF],   // GPIO
                                                                               [32'h3000_2000:32'h3000_2FFF],   // SPI
                                                                               [32'h3000_3000:32'h3000_3FFF],   // I2C
                                                                               [32'h3000_4000:32'h3000_4FFF],   // TIMER
                                                                               [32'h3000_5000:32'h3000_5FFF],   // PLIC
                                                                               [32'h3001_0000:32'h3001_BFFF]};} // CLINT
                                                       )begin
     `uvm_error(get_type_name(), "Randomization failed")
  end
  axi4LiteMasterRead32bitsTransferSeq.start(p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterReadSequencer);


 endtask : body

`endif
