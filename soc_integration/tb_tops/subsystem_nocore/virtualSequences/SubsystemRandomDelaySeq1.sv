`ifndef SUBSYSTEMRANDOMDELAYSEQ_INCLUDED_
`define SUBSYSTEMRANDOMDELAYSEQ_INCLUDED_

// 6.8 (TP-6.8-03): many back-to-back transactions with random valid and ready delays.
// Options: +RDLY_TXNS=<n> (default 300), +RDLY_MAX=<cycles> (default 7; write delays are 3 bits so they are capped at 7),
// +RDLY_CONCURRENT=1 runs a writer and a reader at the same time (TP-6.6-05, outstanding).
class SubsystemRandomDelaySeq extends MasterVIPSlaveIPVirtualBaseSeq;
  `uvm_object_utils(SubsystemRandomDelaySeq)

  Axi4LiteMasterWrite32bitsTransferSeq writeSeq;
  Axi4LiteMasterRead32bitsTransferSeq  readSeq;

  int unsigned numTxn = 300;
  int unsigned maxDly = 7;
  int unsigned maxWr  = 7;
  bit [31:0]   addr;
  int unsigned dAw, dW, dB, dAr, dR;
  int unsigned concurrent = 0;

  extern function new(string name = "SubsystemRandomDelaySeq");
  extern task body();
endclass : SubsystemRandomDelaySeq

function SubsystemRandomDelaySeq::new(string name = "SubsystemRandomDelaySeq");
  super.new(name);
endfunction : new

task SubsystemRandomDelaySeq::body();
  bit [31:0]   targets[2] = '{32'h3000_1180, 32'h3001_4000};  // GPIO_OUT, CLINT CMP_L0
  int unsigned n_wr, n_rd, n_dly, max_seen;

  super.body();
  begin   // wait for the DUT reset synchronizer to release
    uvm_hdl_data_t t;
    for (int n = 0; n < 250 && !(uvm_hdl_read("SubsystemHdlTop.dut.rst_sync_n", t) && t[0] === 1'b1); n++) #20ns;
    #100ns;
  end

  void'($value$plusargs("RDLY_TXNS=%d", numTxn));
  void'($value$plusargs("RDLY_MAX=%d",  maxDly));
  void'($value$plusargs("RDLY_CONCURRENT=%d", concurrent));
  if (maxDly > 31) maxDly = 31;          // read delays are 5 bits
  maxWr = (maxDly > 7) ? 7 : maxDly;    // write delays are 3 bits

  writeSeq = Axi4LiteMasterWrite32bitsTransferSeq::type_id::create("writeSeq");
  readSeq  = Axi4LiteMasterRead32bitsTransferSeq::type_id::create("readSeq");

  `uvm_info(get_type_name(), $sformatf("Starting random delay traffic: %0d transactions, write delays 0..%0d, read delays 0..%0d", numTxn, maxWr, maxDly), UVM_LOW)

  if (concurrent) begin
    // writer and reader run together, so the bridge sees overlapping transactions
    fork
      begin : W_THREAD
        bit [31:0] wa;
        int unsigned w1, w2, w3;
        for (int i = 0; i < numTxn; i++) begin
          wa = targets[$urandom_range(1, 0)];
          w1 = $urandom_range(maxWr, 0); w2 = $urandom_range(maxWr, 0); w3 = $urandom_range(maxWr, 0);
          if (!writeSeq.randomize() with {
                awaddrSeq == local::wa; wstrbSeq == 4'b1111;
                delayForAwvalidSeq == local::w1; delayForWvalidSeq == local::w2; delayForBreadySeq == local::w3;
              }) begin
            `uvm_error(get_type_name(), "Write randomization failed")
            continue;
          end
          writeSeq.start(p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterWriteSequencer);
          n_wr++;
        end
      end
      begin : R_THREAD
        bit [31:0] ra;
        int unsigned r1, r2;
        for (int i = 0; i < numTxn; i++) begin
          ra = targets[$urandom_range(1, 0)];
          r1 = $urandom_range(maxDly, 0); r2 = $urandom_range(maxDly, 0);
          if (!readSeq.randomize() with {
                araddrSeq == local::ra;
                delayForArvalidSeq == local::r1; delayForRreadySeq == local::r2;
              }) begin
            `uvm_error(get_type_name(), "Read randomization failed")
            continue;
          end
          readSeq.start(p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterReadSequencer);
          n_rd++;
        end
      end
    join
    `uvm_info(get_type_name(), $sformatf("RDLY_RESULT (concurrent): writes=%0d reads=%0d", n_wr, n_rd), UVM_NONE)
    return;
  end

  for (int i = 0; i < numTxn; i++) begin
    addr = targets[$urandom_range(1, 0)];
    dAw = $urandom_range(maxWr, 0);
    dW  = $urandom_range(maxWr, 0);
    dB  = $urandom_range(maxWr, 0);
    dAr = $urandom_range(maxDly, 0);
    dR  = $urandom_range(maxDly, 0);

    if ($urandom_range(1, 0)) begin
      if (!writeSeq.randomize() with {
            awaddrSeq == local::addr;
            wstrbSeq  == 4'b1111;
            delayForAwvalidSeq == local::dAw;
            delayForWvalidSeq  == local::dW;
            delayForBreadySeq  == local::dB;
          }) begin
        `uvm_error(get_type_name(), "Write randomization failed")
        continue;
      end
      writeSeq.start(p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterWriteSequencer);
      n_wr++;
    end else begin
      if (!readSeq.randomize() with {
            araddrSeq == local::addr;
            delayForArvalidSeq == local::dAr;
            delayForRreadySeq  == local::dR;
          }) begin
        `uvm_error(get_type_name(), "Read randomization failed")
        continue;
      end
      readSeq.start(p_sequencer.axi4LiteMasterVirtualSequencer.axi4LiteMasterReadSequencer);
      n_rd++;
    end
    if (dAw + dW + dB + dAr + dR > 0) n_dly++;
    if (dB > max_seen) max_seen = dB;
    if (dR > max_seen) max_seen = dR;
  end

  `uvm_info(get_type_name(), $sformatf("RDLY_RESULT: writes=%0d reads=%0d with_nonzero_delay=%0d max_ready_delay=%0d",
                                       n_wr, n_rd, n_dly, max_seen), UVM_NONE)
endtask : body

`endif
