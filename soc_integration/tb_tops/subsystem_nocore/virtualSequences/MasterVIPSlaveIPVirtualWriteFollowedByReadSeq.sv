`ifndef MASTERVIPSLAVEIPVIRTUALWRITEFOLLOWEDBYREADSEQ_INCLUDED_
`define MASTERVIPSLAVEIPVIRTUALWRITEFOLLOWEDBYREADSEQ_INCLUDED_

class MasterVIPSlaveIPVirtualWriteFollowedByReadSeq extends MasterVIPSlaveIPVirtualBaseSeq;
  `uvm_object_utils(MasterVIPSlaveIPVirtualWriteFollowedByReadSeq)

  Axi4LiteMasterWrite32bitsTransferSeq axi4LiteMasterWrite32bitsTransferSeq;
  Axi4LiteMasterRead32bitsTransferSeq axi4LiteMasterRead32bitsTransferSeq;

  extern function new(string name = "MasterVIPSlaveIPVirtualWriteFollowedByReadSeq");
  extern task body();
endclass : MasterVIPSlaveIPVirtualWriteFollowedByReadSeq

function MasterVIPSlaveIPVirtualWriteFollowedByReadSeq::new(string name = "MasterVIPSlaveIPVirtualWriteFollowedByReadSeq");
  super.new(name);
endfunction : new

task MasterVIPSlaveIPVirtualWriteFollowedByReadSeq::body();
  bit [31:0] target_addr;

  axi4LiteMasterWrite32bitsTransferSeq = Axi4LiteMasterWrite32bitsTransferSeq::type_id::create("axi4LiteMasterWrite32bitsTransferSeq");
  axi4LiteMasterRead32bitsTransferSeq = Axi4LiteMasterRead32bitsTransferSeq::type_id::create("axi4LiteMasterRead32bitsTransferSeq");

  `uvm_info(get_type_name(), $sformatf("Insdie Body Seq start MasterVIPSlaveIPVirtualWriteFollowedByReadSeq"), UVM_NONE);

  // Pick one real, mapped address, shared by both write and read below.
  // Previously this targeted 0xffff_abcd (unmapped) and ran write/read
  // CONCURRENTLY via fork/join, so the read could race the write and
  // never actually validated readback data. Fixed to pick a real
  // address and run write, then read, sequentially.
  if (!std::randomize(target_addr) with {
        target_addr inside {[32'h3000_0000:32'h3000_0FFF],   // UART
                             [32'h3000_1000:32'h3000_1FFF],   // GPIO
                             [32'h3000_2000:32'h3000_2FFF],   // SPI
                             [32'h3000_3000:32'h3000_3FFF],   // I2C
                             [32'h3000_4000:32'h3000_4FFF],   // TIMER
                             [32'h3000_5000:32'h3000_5FFF],   // PLIC
                             [32'h3001_0000:32'h3001_BFFF]};  // CLINT
      }) begin
    `uvm_error(get_type_name(), "Address randomization failed")
  end

  if(!axi4LiteMasterWrite32bitsTransferSeq.randomize() with {delayForAwvalidSeq < delayForWvalidSeq;
                                                              awaddrSeq == target_addr;
                                                              wdataSeq dist {32'hffff_ffff:/4, 32'haaaa_aaaa:/4, [0:$]:/2};
                                                              wstrbSeq == 4'b1111;}
                                                        ) begin
       `uvm_error(get_type_name(), "Randomization failed : Inside MasterVIPSlaveIPVirtualWriteSeq")
  end

  // Write first, then read — sequential, not concurrent, so the read
  // genuinely observes the DUT state after the write has completed.
  axi4LiteMasterWrite32bitsTransferSeq.start(p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterWriteSequencer);

  if(!axi4LiteMasterRead32bitsTransferSeq.randomize() with {araddrSeq == target_addr;})begin
       `uvm_error(get_type_name(), "Randomization failed")
  end

  axi4LiteMasterRead32bitsTransferSeq.start(p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterReadSequencer);

 endtask : body

`endif
