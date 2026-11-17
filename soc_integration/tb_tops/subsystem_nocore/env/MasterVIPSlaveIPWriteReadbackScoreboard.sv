`ifndef MASTERVIPSLAVEIPWRITEREADBACKSCOREBOARD_INCLUDED_
`define MASTERVIPSLAVEIPWRITEREADBACKSCOREBOARD_INCLUDED_

// Lightweight self-checking scoreboard for write-then-readback tests.
// Taps the MASTER-side write and read response analysis ports only —
// no dependency on the slave VIP (which drives nothing in this no-core
// topology; see MasterVIPSlaveIPScoreboard for why that one is disabled
// here). Records each completed write's {addr, data}; on each completed
// read, compares rdata against the last write seen at that address.
class MasterVIPSlaveIPWriteReadbackScoreboard extends uvm_scoreboard;
  `uvm_component_utils(MasterVIPSlaveIPWriteReadbackScoreboard)

  uvm_analysis_imp#(Axi4LiteMasterWriteTransaction, MasterVIPSlaveIPWriteReadbackScoreboard) writeExport;
  uvm_analysis_imp#(Axi4LiteMasterReadTransaction,  MasterVIPSlaveIPWriteReadbackScoreboard)  readExport;

  // addr -> last data written to it
  logic [31:0] writtenData [logic [31:0]];

  int unsigned matchCount;
  int unsigned mismatchCount;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    writeExport = new("writeExport", this);
    readExport  = new("readExport", this);
  endfunction : new

  virtual function void write(Axi4LiteMasterWriteTransaction tx);
    writtenData[tx.awaddr] = tx.wdata;
    `uvm_info(get_type_name(),
      $sformatf("Recorded write: addr=0x%0h data=0x%0h", tx.awaddr, tx.wdata),
      UVM_MEDIUM)
  endfunction : write

  virtual function void write(Axi4LiteMasterReadTransaction tx);
    if (!writtenData.exists(tx.araddr)) begin
      `uvm_info(get_type_name(),
        $sformatf("Read from addr=0x%0h (no prior write recorded to this address — not checked)", tx.araddr),
        UVM_MEDIUM)
      return;
    end
    if (tx.rdata !== writtenData[tx.araddr]) begin
      mismatchCount++;
      `uvm_error(get_type_name(),
        $sformatf("READBACK MISMATCH addr=0x%0h: wrote=0x%0h read=0x%0h",
                  tx.araddr, writtenData[tx.araddr], tx.rdata))
    end else begin
      matchCount++;
      `uvm_info(get_type_name(),
        $sformatf("Readback OK addr=0x%0h data=0x%0h", tx.araddr, tx.rdata),
        UVM_MEDIUM)
    end
  endfunction : write

  virtual function void report_phase(uvm_phase phase);
    `uvm_info(get_type_name(),
      $sformatf("Write-readback summary: %0d match, %0d mismatch", matchCount, mismatchCount),
      UVM_NONE)
  endfunction : report_phase

endclass : MasterVIPSlaveIPWriteReadbackScoreboard

`endif
