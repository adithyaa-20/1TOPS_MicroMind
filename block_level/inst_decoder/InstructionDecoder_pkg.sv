// InstructionDecoder_pkg.sv
package InstructionDecoder_pkg;
    import uvm_pkg::*;
    import riscv_pkg::*;
    `include "uvm_macros.svh"
    `include "InstructionDecoder_seq_item.sv"
    `include "InstructionDecoder_sequencer.sv"
    `include "InstructionDecoder_seq.sv"
    `include "InstructionDecoder_driver.sv"
    `include "InstructionDecoder_monitor.sv"
    `include "InstructionDecoder_agent.sv"
    `include "InstructionDecoder_scoreboard.sv"
    `include "InstructionDecoder_coverage.sv"
    `include "InstructionDecoder_env.sv"
    `include "InstructionDecoder_test.sv"
endpackage : InstructionDecoder_pkg
