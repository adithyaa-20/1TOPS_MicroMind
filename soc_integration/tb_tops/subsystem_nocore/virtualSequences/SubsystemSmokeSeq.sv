`ifndef SUBSYSTEMSMOKESEQ_INCLUDED_
`define SUBSYSTEMSMOKESEQ_INCLUDED_

class SubsystemSmokeSeq extends uvm_sequence;
  `uvm_object_utils(SubsystemSmokeSeq)

  `uvm_declare_p_sequencer(MasterVIPSlaveIPVirtualSequencer)

  Axi4LiteMasterWrite32bitsTransferSeq masterWriteSeq;
  Axi4LiteMasterRead32bitsTransferSeq  masterReadSeq;

  extern function new(string name = "SubsystemSmokeSeq");
  extern virtual task body();

endclass : SubsystemSmokeSeq

function SubsystemSmokeSeq::new(string name = "SubsystemSmokeSeq");
  super.new(name);
endfunction : new

task SubsystemSmokeSeq::body();
  // Single write, then single read, to UART's base address
  // (subsystem_addr_map_pkg::UART_R.lo == 32'h3000_0000).
  masterWriteSeq = Axi4LiteMasterWrite32bitsTransferSeq::type_id::create("masterWriteSeq");
  if (!masterWriteSeq.randomize() with {awaddrSeq == subsystem_addr_map_pkg::UART_R.lo;})
    `uvm_fatal(get_type_name(), "masterWriteSeq randomize failed")
  masterWriteSeq.start(p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterWriteSequencer);

  masterReadSeq = Axi4LiteMasterRead32bitsTransferSeq::type_id::create("masterReadSeq");
  if (!masterReadSeq.randomize() with {araddrSeq == subsystem_addr_map_pkg::UART_R.lo;})
    `uvm_fatal(get_type_name(), "masterReadSeq randomize failed")
  masterReadSeq.start(p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterReadSequencer);

endtask : body

`endif
