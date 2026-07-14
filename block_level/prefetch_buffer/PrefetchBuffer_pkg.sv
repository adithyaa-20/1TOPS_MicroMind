//------------------------------------------------------------------------
// PrefetchBuffer_pkg.sv
// UVM package - includes every class file in dependency order.
//------------------------------------------------------------------------
package PrefetchBuffer_pkg;

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    // Sequence items
    `include "PrefetchBuffer_fetch_seq_item.sv"
    `include "PrefetchBuffer_decode_seq_item.sv"

    // Sequencers (typedefs)
    `include "PrefetchBuffer_sequencer.sv"

    // Drivers
    `include "PrefetchBuffer_fetch_driver.sv"
    `include "PrefetchBuffer_decode_driver.sv"

    // Agents
    `include "PrefetchBuffer_agent.sv"

    // Monitor / transaction
    `include "PrefetchBuffer_monitor.sv"

    // Scoreboard
    `include "PrefetchBuffer_scoreboard.sv"

    // Coverage
    `include "PrefetchBuffer_coverage.sv"

    // Virtual sequencer
    `include "PrefetchBuffer_vseqr.sv"

    // Reusable low-level sequences
    `include "PrefetchBuffer_fetch_seq.sv"
    `include "PrefetchBuffer_decode_seq.sv"

    // Virtual sequence base + all TC01-TC41 virtual sequences
    `include "PrefetchBuffer_base_vseq.sv"
    `include "PrefetchBuffer_vseq_directed.sv"
    `include "PrefetchBuffer_vseq_random.sv"
    `include "PrefetchBuffer_vseq_corner.sv"
    `include "PrefetchBuffer_vseq_stress.sv"

    // Environment
    `include "PrefetchBuffer_env.sv"

    // Tests
    `include "PrefetchBuffer_test.sv"

endpackage : PrefetchBuffer_pkg
