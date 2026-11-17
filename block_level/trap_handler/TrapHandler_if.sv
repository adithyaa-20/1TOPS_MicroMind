// ============================================================
// TrapHandler_if.sv — Interface for TrapHandler DUT
// ============================================================

`include "header.vh"

interface TrapHandler_if #(parameter DATA_WIDTH = 32) (input logic clk);

    // ---------- Inputs to DUT ----------
    logic                    illegal_inst;
    logic                    misalign_load;
    logic                    misalign_store;
    logic                    load_fault;
    logic                    store_fault;
    logic                    instruction_access_fault;
    logic [DATA_WIDTH-1:0]   if_id_pc_out;
    logic [DATA_WIDTH-1:0]   id_ex_pc_out;
    logic [DATA_WIDTH-1:0]   current_pc;
    logic [DATA_WIDTH-1:0]   jalr_pc;
    logic                    ecall;
    logic                    ebreak;
    logic                    irq_external;
    logic                    irq_timer;
    logic                    irq_software;
    logic [DATA_WIDTH-1:0]   inst_out;
    logic                    global_mie;
    logic [DATA_WIDTH-1:0]   bad_address;
    logic                    instruction_address_misalign;
    logic [DATA_WIDTH-1:0]   mie_bits;

    // Drive safe defaults at time 0 so the first posedge never samples X
    initial begin
        illegal_inst                 = 1'b0;
        misalign_load                = 1'b0;
        misalign_store               = 1'b0;
        load_fault                   = 1'b0;
        store_fault                  = 1'b0;
        instruction_access_fault     = 1'b0;
        if_id_pc_out                 = '0;
        id_ex_pc_out                 = '0;
        current_pc                   = '0;
        jalr_pc                      = '0;
        ecall                        = 1'b0;
        ebreak                       = 1'b0;
        irq_external                 = 1'b0;
        irq_timer                    = 1'b0;
        irq_software                 = 1'b0;
        inst_out                     = '0;
        global_mie                   = 1'b0;
        bad_address                  = '0;
        instruction_address_misalign = 1'b0;
        mie_bits                     = '0;
    end

    // ---------- Outputs from DUT ----------
    logic                    trap_flush;
    logic                    trap_taken;
    logic                    ie_trap;          // NEW
    logic                    exception_taken;
    logic [3:0]              exception_code;
    logic                    interrupt_taken;
    logic [3:0]              interrupt_code;
    logic [DATA_WIDTH-1:0]   pc_location;
    logic [DATA_WIDTH-1:0]   mtval_data;

    // ---------- Clocking Block (driver) ----------
    clocking driver_cb @(posedge clk);
        default input #1 output #1;
        output illegal_inst;
        output misalign_load;
        output misalign_store;
        output load_fault;
        output store_fault;
        output instruction_access_fault;
        output if_id_pc_out;
        output id_ex_pc_out;
        output current_pc;
        output jalr_pc;
        output ecall;
        output ebreak;
        output irq_external;
        output irq_timer;
        output irq_software;
        output inst_out;
        output global_mie;
        output bad_address;
        output instruction_address_misalign;
        output mie_bits;
    endclocking

    // ---------- Clocking Block (monitor) ----------
    clocking monitor_cb @(posedge clk);
        default input #1 output #1;
        input illegal_inst;
        input misalign_load;
        input misalign_store;
        input load_fault;
        input store_fault;
        input instruction_access_fault;
        input if_id_pc_out;
        input id_ex_pc_out;
        input current_pc;
        input jalr_pc;
        input ecall;
        input ebreak;
        input irq_external;
        input irq_timer;
        input irq_software;
        input inst_out;
        input global_mie;
        input bad_address;
        input instruction_address_misalign;
        input mie_bits;
        input trap_flush;
        input trap_taken;
        input ie_trap;                         // NEW
        input exception_taken;
        input exception_code;
        input interrupt_taken;
        input interrupt_code;
        input pc_location;
        input mtval_data;
    endclocking

    modport DRIVER  (clocking driver_cb,  input clk);
    modport MONITOR (clocking monitor_cb, input clk);

endinterface : TrapHandler_if
