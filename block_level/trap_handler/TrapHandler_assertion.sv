// ============================================================
// TrapHandler_assertion.sv — SVA Assertions bound to DUT (new RTL)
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
    input wire ie_trap,
    input wire exception_taken,
    input wire [3:0] exception_code,
    input wire interrupt_taken,
    input wire [3:0] interrupt_code,
    input wire [DATA_WIDTH-1:0] pc_location,
    input wire [DATA_WIDTH-1:0] mtval_data
);

    // ---------------- Priority-qualified select wires ----------------
    wire ext_en = irq_external && global_mie && (|(mie_bits & `MEIE));
    wire tmr_en = irq_timer    && global_mie && (|(mie_bits & `MTIE));
    wire sw_en  = irq_software && global_mie && (|(mie_bits & `MSIE));
    wire any_irq = ext_en | tmr_en | sw_en;

    wire sel_ext = ext_en;
    wire sel_tmr = !ext_en && tmr_en;
    wire sel_sw  = !ext_en && !tmr_en && sw_en;
    wire sel_iaf = !any_irq && instruction_access_fault;
    wire sel_ill = !any_irq && !instruction_access_fault && illegal_inst;
    wire sel_ml  = !any_irq && !instruction_access_fault && !illegal_inst && misalign_load;
    wire sel_ms  = !any_irq && !instruction_access_fault && !illegal_inst && !misalign_load &&
                   misalign_store;
    wire sel_lf  = !any_irq && !instruction_access_fault && !illegal_inst && !misalign_load &&
                   !misalign_store && load_fault;
    wire sel_sf  = !any_irq && !instruction_access_fault && !illegal_inst && !misalign_load &&
                   !misalign_store && !load_fault && store_fault;
    wire sel_iam = !any_irq && !instruction_access_fault && !illegal_inst && !misalign_load &&
                   !misalign_store && !load_fault && !store_fault && instruction_address_misalign;
    wire sel_ec  = !any_irq && !instruction_access_fault && !illegal_inst && !misalign_load &&
                   !misalign_store && !load_fault && !store_fault && !instruction_address_misalign &&
                   ecall;
    wire sel_eb  = !any_irq && !instruction_access_fault && !illegal_inst && !misalign_load &&
                   !misalign_store && !load_fault && !store_fault && !instruction_address_misalign &&
                   !ecall && ebreak;

    wire any_exc = instruction_access_fault | illegal_inst | misalign_load | misalign_store |
                   load_fault | store_fault | instruction_address_misalign | ecall | ebreak;
    wire any_src = any_irq | any_exc;

    wire [DATA_WIDTH-1:0] ZERO = {DATA_WIDTH{1'b0}};

    // ---------------- Global checks ----------------
    A_TRAP_FLUSH_EQ_TAKEN : assert property (@(posedge clk) disable iff (!rst_n)
        trap_taken === trap_flush)
    else $error("trap_flush must equal trap_taken");

    A_TRAP_IFF_SOURCE : assert property (@(posedge clk) disable iff (!rst_n)
        trap_taken === any_src)
    else $error("trap_taken must be 1 exactly when an enabled source is active");

    A_EXC_INT_MUTEX : assert property (@(posedge clk) disable iff (!rst_n)
        !(exception_taken && interrupt_taken))
    else $error("exception_taken and interrupt_taken both high");

    A_IE_TRAP_IMPLIES_TRAP : assert property (@(posedge clk) disable iff (!rst_n)
        ie_trap |-> trap_taken)
    else $error("ie_trap asserted without trap_taken");

    A_MASKED_WHEN_MIE_OFF : assert property (@(posedge clk) disable iff (!rst_n)
        (!global_mie) |-> (!interrupt_taken))
    else $error("Interrupt taken while global_mie is low");

    A_NO_TRAP_DEFAULTS : assert property (@(posedge clk) disable iff (!rst_n)
        (!any_src) |-> (!trap_taken && !trap_flush && !ie_trap &&
                        !exception_taken && !interrupt_taken &&
                        exception_code === `INSTRUCTION_ADDRESS_MISALIGNED &&
                        interrupt_code === 4'd0 &&
                        pc_location === ZERO && mtval_data === ZERO))
    else $error("Non-default output with no active trap source");

    // ---------------- Interrupts: PC = id_ex_pc_out, ie_trap = 1, mtval = 0 ----------------
    A_EXT_IRQ : assert property (@(posedge clk) disable iff (!rst_n)
        sel_ext |-> (interrupt_taken && !exception_taken && interrupt_code === `EXTERNAL_INTERRUPT &&
                     ie_trap && pc_location === id_ex_pc_out && mtval_data === ZERO))
    else $error("External IRQ outputs wrong");

    A_TMR_IRQ : assert property (@(posedge clk) disable iff (!rst_n)
        sel_tmr |-> (interrupt_taken && !exception_taken && interrupt_code === `TIMER_INTERRUPT &&
                     ie_trap && pc_location === id_ex_pc_out && mtval_data === ZERO))
    else $error("Timer IRQ outputs wrong");

    A_SW_IRQ : assert property (@(posedge clk) disable iff (!rst_n)
        sel_sw |-> (interrupt_taken && !exception_taken && interrupt_code === `SOFTWARE_INTERRUPT &&
                    ie_trap && pc_location === id_ex_pc_out && mtval_data === ZERO))
    else $error("Software IRQ outputs wrong");

    // ---------------- Fetch / ID-stage exceptions: ie_trap = 0 ----------------
    A_IAF : assert property (@(posedge clk) disable iff (!rst_n)
        sel_iaf |-> (exception_taken && !interrupt_taken && exception_code === `INSTRUCTION_ACCESS_FAULT &&
                     !ie_trap && pc_location === current_pc && mtval_data === current_pc))
    else $error("Instruction access fault: pc/mtval must be current_pc, ie_trap 0");

    A_ILLEGAL : assert property (@(posedge clk) disable iff (!rst_n)
        sel_ill |-> (exception_taken && exception_code === `ILLEGAL_INSTRUCTION &&
                     !ie_trap && pc_location === if_id_pc_out && mtval_data === inst_out))
    else $error("Illegal instruction: pc must be if_id_pc_out, mtval inst_out, ie_trap 0");

    A_ECALL : assert property (@(posedge clk) disable iff (!rst_n)
        sel_ec |-> (exception_taken && exception_code === `ECALL &&
                    !ie_trap && pc_location === if_id_pc_out && mtval_data === ZERO))
    else $error("ECALL: pc must be if_id_pc_out, mtval 0, ie_trap 0");

    A_EBREAK : assert property (@(posedge clk) disable iff (!rst_n)
        sel_eb |-> (exception_taken && exception_code === `EBREAK &&
                    !ie_trap && pc_location === if_id_pc_out && mtval_data === if_id_pc_out))
    else $error("EBREAK: pc/mtval must be if_id_pc_out, ie_trap 0");

    // ---------------- IE-stage exceptions: PC = id_ex_pc_out, ie_trap = 1 ----------------
    A_MISALIGN_LOAD : assert property (@(posedge clk) disable iff (!rst_n)
        sel_ml |-> (exception_taken && exception_code === `LOAD_MISALIGNED &&
                    ie_trap && pc_location === id_ex_pc_out && mtval_data === bad_address))
    else $error("Misaligned load outputs wrong");

    A_MISALIGN_STORE : assert property (@(posedge clk) disable iff (!rst_n)
        sel_ms |-> (exception_taken && exception_code === `STORE_MISALIGNED &&
                    ie_trap && pc_location === id_ex_pc_out && mtval_data === bad_address))
    else $error("Misaligned store outputs wrong");

    A_LOAD_FAULT : assert property (@(posedge clk) disable iff (!rst_n)
        sel_lf |-> (exception_taken && exception_code === `LOAD_FAULT &&
                    ie_trap && pc_location === id_ex_pc_out && mtval_data === bad_address))
    else $error("Load fault outputs wrong");

    A_STORE_FAULT : assert property (@(posedge clk) disable iff (!rst_n)
        sel_sf |-> (exception_taken && exception_code === `STORE_FAULT &&
                    ie_trap && pc_location === id_ex_pc_out && mtval_data === bad_address))
    else $error("Store fault outputs wrong");

    A_IAM : assert property (@(posedge clk) disable iff (!rst_n)
        sel_iam |-> (exception_taken && exception_code === `INSTRUCTION_ADDRESS_MISALIGNED &&
                     ie_trap && pc_location === id_ex_pc_out && mtval_data === jalr_pc))
    else $error("Instruction address misalign outputs wrong");

endmodule : TrapHandler_assertion
