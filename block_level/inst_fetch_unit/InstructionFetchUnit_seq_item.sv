//=============================================================================
// InstructionFetchUnit_seq_item.sv
// One item == one driver action. Two flavors selected by `ctrl_only`:
//   ctrl_only = 0 : a full fetch transaction (drives the AR+R AXI handshake
//                   with the given timing/response, optionally injecting a
//                   flush at flush_offset cycles from the start of the item)
//   ctrl_only = 1 : a lightweight control-only update (pc_current / flush_i
//                   pulse only, no AXI handshake) - used for TC_DIR_11
//                   (pc changes mid-transaction) and TC_RAND_02 (unconstrained
//                   per-cycle pc/flush toggling run alongside fetches).
//=============================================================================
`ifndef INSTRUCTIONFETCHUNIT_SEQ_ITEM_SV
`define INSTRUCTIONFETCHUNIT_SEQ_ITEM_SV

class InstructionFetchUnit_seq_item extends uvm_sequence_item;

  rand bit [31:0]    pc_current;
  rand bit           flush_assert;   // assert flush_i once during this item
  rand int unsigned  flush_offset;   // cycle offset (from item start) flush_i pulses on
  rand int unsigned  ar_delay;       // cycles of arready=0 before the AR handshake
  rand int unsigned  r_delay;        // cycles of rvalid=0 before the R handshake
  rand bit [1:0]     rresp;          // 00=OKAY 01=EXOKAY 10=SLVERR 11=DECERR
  rand bit           early_rvalid;   // if set, assert rvalid one cycle early so it
                                      // overlaps the ADDR->WAIT_R transition (rvalid=1,
                                      // rready=0) - cond coverage closure, lines 95/134

  rand bit ctrl_only;            // see header comment
  rand bit force_illegal_state;  // one-shot: request FSM state=2'b11 force (TC_DIR_10/TC_ILL_02)
  rand bit inject_async_reset;   // one-shot: pulse rst_n asynchronously mid-item (TC_DIR_09)
  rand bit hold_arready_low;     // never assert arready - unresponsive bus (TC_ILL_03)
  rand int unsigned watchdog_cycles; // safety bound while hold_arready_low is set

  constraint c_watchdog_default {
    soft watchdog_cycles == 200;
  }

  constraint c_delays_default {
    soft ar_delay inside {[0:10]};
    soft r_delay  inside {[0:10]};
  }
  constraint c_early_rvalid_default {
    soft early_rvalid == 1'b0;
  }

  constraint c_flush_offset_default {
    flush_offset inside {[0:15]};
  }

  constraint c_rresp_dist {
    rresp dist { 2'b00 := 90, 2'b01 := 3, 2'b10 := 5, 2'b11 := 2 };
  }

  `uvm_object_utils_begin(InstructionFetchUnit_seq_item)
    `uvm_field_int(pc_current,     UVM_ALL_ON)
    `uvm_field_int(flush_assert,   UVM_ALL_ON)
    `uvm_field_int(flush_offset,   UVM_ALL_ON)
    `uvm_field_int(ar_delay,       UVM_ALL_ON)
    `uvm_field_int(r_delay,        UVM_ALL_ON)
    `uvm_field_int(rresp,          UVM_ALL_ON)
    `uvm_field_int(early_rvalid,   UVM_ALL_ON)
    `uvm_field_int(ctrl_only,      UVM_ALL_ON)
    `uvm_field_int(force_illegal_state, UVM_ALL_ON)
    `uvm_field_int(inject_async_reset,  UVM_ALL_ON)
    `uvm_field_int(hold_arready_low,    UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "InstructionFetchUnit_seq_item");
    super.new(name);
  endfunction

endclass

`endif
