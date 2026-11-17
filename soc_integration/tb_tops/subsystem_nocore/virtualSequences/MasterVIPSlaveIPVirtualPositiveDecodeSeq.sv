`ifndef MASTERVIPSLAVEIPVIRTUALPOSITIVEDECODESEQ_INCLUDED_
`define MASTERVIPSLAVEIPVIRTUALPOSITIVEDECODESEQ_INCLUDED_

// Positive address decode: every mapped IP range must accept accesses.
// Hits first word, second word and last word of each range.
class MasterVIPSlaveIPVirtualPositiveDecodeSeq extends MasterVIPSlaveIPVirtualBaseSeq;
  `uvm_object_utils(MasterVIPSlaveIPVirtualPositiveDecodeSeq)

  Axi4LiteMasterWrite32bitsTransferSeq axi4LiteMasterWrite32bitsTransferSeq;
  Axi4LiteMasterRead32bitsTransferSeq  axi4LiteMasterRead32bitsTransferSeq;

  extern function new(string name = "MasterVIPSlaveIPVirtualPositiveDecodeSeq");
  extern task body();
endclass : MasterVIPSlaveIPVirtualPositiveDecodeSeq

function MasterVIPSlaveIPVirtualPositiveDecodeSeq::new(string name = "MasterVIPSlaveIPVirtualPositiveDecodeSeq");
  super.new(name);
endfunction : new

task MasterVIPSlaveIPVirtualPositiveDecodeSeq::body();
  bit [31:0] bases [7] = '{32'h3000_0000, 32'h3000_1000, 32'h3000_2000, 32'h3000_3000,
                           32'h3000_4000, 32'h3000_5000, 32'h3001_0000};
  bit [31:0] lasts [7] = '{32'h3000_0FFC, 32'h3000_1FFC, 32'h3000_2FFC, 32'h3000_3FFC,
                           32'h3000_4FFC, 32'h3000_5FFC, 32'h3001_BFFC};
  string     names [7] = '{"UART","GPIO","SPI","I2C","TIMER","PLIC","CLINT"};
  bit [31:0] addrs [3];

  foreach (bases[i]) begin
    addrs = '{bases[i], bases[i] + 32'h4, lasts[i]};
    foreach (addrs[j]) begin
      axi4LiteMasterWrite32bitsTransferSeq = Axi4LiteMasterWrite32bitsTransferSeq::type_id::create("wr");
      axi4LiteMasterRead32bitsTransferSeq  = Axi4LiteMasterRead32bitsTransferSeq::type_id::create("rd");

      `uvm_info(get_type_name(), $sformatf("Decode check %s addr=0x%0h", names[i], addrs[j]), UVM_LOW)

      if (!axi4LiteMasterWrite32bitsTransferSeq.randomize() with {
            delayForAwvalidSeq < delayForWvalidSeq;
            awaddrSeq == addrs[j];
            wstrbSeq  == 4'b1111;}) begin
        `uvm_error(get_type_name(), "Write randomization failed")
      end
      axi4LiteMasterWrite32bitsTransferSeq.start(p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterWriteSequencer);

      if (!axi4LiteMasterRead32bitsTransferSeq.randomize() with {araddrSeq == addrs[j];}) begin
        `uvm_error(get_type_name(), "Read randomization failed")
      end
      axi4LiteMasterRead32bitsTransferSeq.start(p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterReadSequencer);
    end
  end
endtask : body

`endif
