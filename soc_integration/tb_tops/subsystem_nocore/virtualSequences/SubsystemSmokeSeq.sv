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

  bit [31:0] bases [7] = '{
    32'h3000_0000, 32'h3000_1000, 32'h3000_2000,
    32'h3000_3000, 32'h3000_4000, 32'h3000_5000,
    32'h3001_0000
  };

  bit [31:0] lasts [7] = '{
    32'h3000_0FFC, 32'h3000_1FFC, 32'h3000_2FFC,
    32'h3000_3FFC, 32'h3000_4FFC, 32'h3000_5FFC,
    32'h3001_BFFC
  };

  string names [7] = '{"UART","GPIO","SPI","I2C","TIMER","PLIC","CLINT"};
  bit [31:0] addrs [3];

  foreach (bases[i]) begin
    addrs = '{bases[i], bases[i] + 32'h4, lasts[i]};

    foreach (addrs[j]) begin

      `uvm_info(get_type_name(),
        $sformatf("Decode check %s addr=0x%08h", names[i], addrs[j]),
        UVM_LOW)

      masterWriteSeq = Axi4LiteMasterWrite32bitsTransferSeq::type_id::create("masterWriteSeq");

      if (!masterWriteSeq.randomize() with {
        delayForAwvalidSeq < delayForWvalidSeq;
        awaddrSeq == addrs[j];
        wstrbSeq == 4'b1111;
      })
        `uvm_fatal(get_type_name(), "Write randomization failed")

      masterWriteSeq.start(
        p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterWriteSequencer
      );

      masterReadSeq = Axi4LiteMasterRead32bitsTransferSeq::type_id::create("masterReadSeq");

      if (!masterReadSeq.randomize() with {
        araddrSeq == addrs[j];
      })
        `uvm_fatal(get_type_name(), "Read randomization failed")

      masterReadSeq.start(
        p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterReadSequencer
      );

    end
  end

  // Unmapped address: expected to select no peripheral.
  `uvm_info(get_type_name(), "Decode check unmapped gap addr=0x3000F000", UVM_LOW)

  masterWriteSeq = Axi4LiteMasterWrite32bitsTransferSeq::type_id::create("gapWriteSeq");
  if (!masterWriteSeq.randomize() with {
    delayForAwvalidSeq < delayForWvalidSeq;
    awaddrSeq == 32'h3000_F000;
    wstrbSeq == 4'b1111;
  })
    `uvm_fatal(get_type_name(), "Gap write randomization failed")

  masterWriteSeq.start(
    p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterWriteSequencer
  );

  masterReadSeq = Axi4LiteMasterRead32bitsTransferSeq::type_id::create("gapReadSeq");
  if (!masterReadSeq.randomize() with {
    araddrSeq == 32'h3000_F000;
  })
    `uvm_fatal(get_type_name(), "Gap read randomization failed")

  masterReadSeq.start(
    p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterReadSequencer
  );

endtask : body

`endif
