// ============================================================
// TrapHandler_assertion.sv — SVA Assertions bound to DUT
// ============================================================

`include "header.vh"

module TrapHandler_assertion #(parameter DATA_WIDTH = 32) (
    input wire clk,
    input wire rst_n,
    // DUT inputs
    input wire illegal_inst,
    input wire misalign_load,
    input wire misalign_store,
    input wire load_fault,
    input wire store_fault,
    input wire instruction_access_fault,
    input wire [DATA_WIDTH-1:0] if_id_pc_out,
    input wire [DATA_WIDTH-1:0] id_ex_pc_out,
    input wire [DATA_WIDTH-1:0] current_pc,
    input wire [DATA_WIDTH-1:0] jalr_pc,
    input wire ecall,
    input wire ebreak,
    input wire irq_external,
    input wire irq_timer,
    input wire irq_software,
    input wire [DATA_WIDTH-1:0] inst_out,
    input wire global_mie,
    input wire [DATA_WIDTH-1:0] bad_address,
    input wire instruction_address_misalign,
    input wire [DATA_WIDTH-1:0] mie_bits,
    // DUT outputs
    input wire trap_flush,
    input wire trap_taken,
    input wire exception_taken,
    input wire [3:0] exception_code,
    input wire interrupt_taken,
    input wire [3:0] interrupt_code,
    input wire [DATA_WIDTH-1:0] pc_location,
    input wire [DATA_WIDTH-1:0] mtval_data
);

    // trap_taken and trap_flush are always equal
    A_TRAP_FLUSH_EQ_TAKEN : assert property (@(posedge clk) disable iff (!rst_n)
        trap_taken === trap_flush)
    else $error("trap_flush must equal trap_taken");

    // When no source is active, no trap is taken
    A_NO_SOURCE_NO_TRAP : assert property (@(posedge clk) disable iff (!rst_n)
        (!illegal_inst && !misalign_load && !misalign_store &&
         !load_fault && !store_fault && !instruction_access_fault &&
         !ecall && !ebreak && !instruction_address_misalign &&
         !(irq_external && global_mie && (mie_bits==`MIE || mie_bits==`MEIE)) &&
         !(irq_timer    && global_mie && (mie_bits==`MIE || mie_bits==`MTIE)) &&
         !(irq_software && global_mie && (mie_bits==`MIE || mie_bits==`MSIE)))
        |-> (!trap_taken && !trap_flush))
    else $error("Trap taken with no active source");

    // exception_taken and interrupt_taken are mutually exclusive
    A_EXC_INT_MUTEX : assert property (@(posedge clk) disable iff (!rst_n)
        !(exception_taken && interrupt_taken))
    else $error("exception_taken and interrupt_taken cannot both be high");

    // External interrupt — code must be EXTERNAL_INTERRUPT
    A_EXT_IRQ_CODE : assert property (@(posedge clk) disable iff (!rst_n)
        (irq_external && global_mie && (mie_bits==`MIE || mie_bits==`MEIE))
        |-> (interrupt_code == `EXTERNAL_INTERRUPT && interrupt_taken && !exception_taken))
    else $error("External IRQ: wrong interrupt_code or exception_taken set");

    // Timer interrupt — code must be TIMER_INTERRUPT
    A_TMR_IRQ_CODE : assert property (@(posedge clk) disable iff (!rst_n)
        (!irq_external || !global_mie || !(mie_bits==`MIE || mie_bits==`MEIE)) &&
        (irq_timer && global_mie && (mie_bits==`MIE || mie_bits==`MTIE))
        |-> (interrupt_code == `TIMER_INTERRUPT && interrupt_taken && !exception_taken))
    else $error("Timer IRQ: wrong interrupt_code");

    // Software interrupt — code must be SOFTWARE_INTERRUPT
    A_SW_IRQ_CODE : assert property (@(posedge clk) disable iff (!rst_n)
        (!irq_external || !global_mie || !(mie_bits==`MIE || mie_bits==`MEIE)) &&
        (!irq_timer    || !global_mie || !(mie_bits==`MIE || mie_bits==`MTIE)) &&
        (irq_software && global_mie && (mie_bits==`MIE || mie_bits==`MSIE))
        |-> (interrupt_code == `SOFTWARE_INTERRUPT && interrupt_taken && !exception_taken))
    else $error("Software IRQ: wrong interrupt_code");

    // Interrupt masked when global_mie is low
    A_MASKED_WHEN_MIE_OFF : assert property (@(posedge clk) disable iff (!rst_n)
        (!global_mie) |-> (!interrupt_taken))
    else $error("Interrupt taken while global_mie is low");

    // Illegal instruction — mtval must hold the instruction word
    A_ILLEGAL_MTVAL : assert property (@(posedge clk) disable iff (!rst_n)
        (!irq_external && !irq_timer && !irq_software &&
         !instruction_access_fault && illegal_inst)
        |-> (mtval_data === inst_out && exception_code === `ILLEGAL_INSTRUCTION))
    else $error("Illegal instruction: mtval or exception_code wrong");

    // Misaligned load — mtval must hold bad_address
    A_MISALIGN_LOAD_MTVAL : assert property (@(posedge clk) disable iff (!rst_n)
        (!irq_external && !irq_timer && !irq_software &&
         !instruction_access_fault && !illegal_inst && misalign_load)
        |-> (mtval_data === bad_address && exception_code === `LOAD_MISALIGNED))
    else $error("Misaligned load: mtval or exception_code wrong");

    // Misaligned store — mtval must hold bad_address
    A_MISALIGN_STORE_MTVAL : assert property (@(posedge clk) disable iff (!rst_n)
        (!irq_external && !irq_timer && !irq_software &&
         !instruction_access_fault && !illegal_inst && !misalign_load && misalign_store)
        |-> (mtval_data === bad_address && exception_code === `STORE_MISALIGNED))
    else $error("Misaligned store: mtval or exception_code wrong");

    // Load fault — mtval must hold bad_address
    A_LOAD_FAULT_MTVAL : assert property (@(posedge clk) disable iff (!rst_n)
        (!irq_external && !irq_timer && !irq_software &&
         !instruction_access_fault && !illegal_inst &&
         !misalign_load && !misalign_store && load_fault)
        |-> (mtval_data === bad_address && exception_code === `LOAD_FAULT))
    else $error("Load fault: mtval or exception_code wrong");

    // Store fault — mtval must hold bad_address
    A_STORE_FAULT_MTVAL : assert property (@(posedge clk) disable iff (!rst_n)
        (!irq_external && !irq_timer && !irq_software &&
         !instruction_access_fault && !illegal_inst &&
         !misalign_load && !misalign_store && !load_fault && store_fault)
        |-> (mtval_data === bad_address && exception_code === `STORE_FAULT))
    else $error("Store fault: mtval or exception_code wrong");

    // Instruction address misalign — mtval must hold jalr_pc
    A_IAM_MTVAL : assert property (@(posedge clk) disable iff (!rst_n)
        (!irq_external && !irq_timer && !irq_software &&
         !instruction_access_fault && !illegal_inst &&
         !misalign_load && !misalign_store && !load_fault && !store_fault &&
         instruction_address_misalign)
        |-> (mtval_data === jalr_pc && exception_code === `INSTRUCTION_ADDRESS_MISALIGNED))
    else $error("IAM: mtval or exception_code wrong");

    // pc_location is always id_ex_pc_out when a trap is taken
    A_PC_LOCATION : assert property (@(posedge clk) disable iff (!rst_n) 
        trap_taken |-> (pc_location === id_ex_pc_out))
    else $error("pc_location must equal id_ex_pc_out when trap is taken");

    // Ecall exception code
    A_ECALL_CODE : assert property (@(posedge clk) disable iff (!rst_n)
        (!irq_external && !irq_timer && !irq_software &&
         !instruction_access_fault && !illegal_inst &&
         !misalign_load && !misalign_store && !load_fault && !store_fault &&
         !instruction_address_misalign && ecall)
        |-> (exception_code === `ECALL && exception_taken))
    else $error("ECALL: wrong exception code");

    // Ebreak exception code
    A_EBREAK_CODE : assert property (@(posedge clk) disable iff (!rst_n)
        (!irq_external && !irq_timer && !irq_software &&
         !instruction_access_fault && !illegal_inst &&
         !misalign_load && !misalign_store && !load_fault && !store_fault &&
         !instruction_address_misalign && !ecall && ebreak)
        |-> (exception_code === `EBREAK && exception_taken))
    else $error("EBREAK: wrong exception code");

endmodule : TrapHandler_assertion
