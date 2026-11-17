`include "header.vh"

// =============================================================================
// csr_unit.v
// Implements: mstatus(0x300), mie(0x304), mtvec(0x305), mscratch(0x340),
//             mepc(0x341), mcause(0x342), mtval(0x343), mip(0x344)
// =============================================================================

module CsrUnit #(
    parameter DATA_WIDTH = 32,
    parameter REG_ADDR_W = 5
)(
    input  wire                    clk,
    input  wire                    rst_n,

    // ---------------- Interrupt request lines (top of block) -------------
    input  wire                    irq_software,   // CLINT.IRQ_SOFTWARE
    input  wire                    irq_external,   // PLIC.IRQ_EXTERNAL
    input  wire                    irq_timer,      // CLINT.IRQ_TIMER

    // ---------------- Decode-stage control (left side) --------------------
    input  wire                    csr_enable,     // IN8T DECODER.CSR_ENABLE
    input  wire [11:0]             csr_addr,       // IF/ID INST_OUT[31:20]
    input  wire [2:0]              funct3,         // IF/ID INST_OUT[14:12]
    input  wire                    mret,           // IN8T DECODER.MRET

    // ---------------- rs1 / zimm mux inputs (moved in from datapath) ------
    input  wire [DATA_WIDTH-1:0]   rd_1,           // REG FILE UNIT.RD_1
    input  wire [REG_ADDR_W-1:0]   zimm,           // Instdecoder.ZIMM
    input  wire                    csr_imm_sel,    // Instdecoder.CSR_IMM_SEL
                                                     // 0 = select rd_1, 1 = select zimm

    // ---------------- TrapHandler interface (names matched exactly) -------
    input  wire                    exception_taken,
    input  wire [3:0]              exception_code,
    input  wire                    interrupt_taken,
    input  wire [3:0]              interrupt_code,
    input  wire [DATA_WIDTH-1:0]   pc_location,    // matches TrapHandler.pc_location
    input  wire [DATA_WIDTH-1:0]   mtval_data,     // matches TrapHandler.mtval_data

    // ---------------- Outputs (right side) ----------------------------------
    output wire [DATA_WIDTH-1:0]   mie_bits,       // feeds back into TrapHandler
    output wire                    global_mie,     // feeds back into TrapHandler
    output reg  [DATA_WIDTH-1:0]   csr_rdata,
    output reg  [DATA_WIDTH-1:0]   mret_pc,
    output reg  [DATA_WIDTH-1:0]   trap_pc
);

    // funct3[1:0] -> requested CSR operation (write / set / clear).
    // funct3[2] is the register-vs-immediate hint at the ISA level, but the
    // actual select line used here is csr_imm_sel, generated explicitly by
    // the decoder (see InstructionDecoder: csr_imm_sel = 0 for CSRRW/S/C,
    // csr_imm_sel = 1 for CSRRWI/SI/CI).
    wire [1:0] csr_operation = funct3[1:0];

    // The eight architectural CSR registers
    reg [DATA_WIDTH-1:0] mstatus_reg;
    reg [DATA_WIDTH-1:0] mie_reg;
    reg [DATA_WIDTH-1:0] mtvec_reg;
    reg [DATA_WIDTH-1:0] mscratch_reg;
    reg [DATA_WIDTH-1:0] mepc_reg;
    reg [DATA_WIDTH-1:0] mcause_reg;
    reg [DATA_WIDTH-1:0] mtval_reg;
    reg                  mip_msip_reg;   // only 3 mip bits are actually implemented
    reg                  mip_mtip_reg;   // -- stored as individual flops, not a
    reg                  mip_meip_reg;   // -- full 32-bit register with dead bits

    // Reconstructed 32-bit mip read value: real bits + hardwired zeros elsewhere
    wire [DATA_WIDTH-1:0] mip_value =
        {{(DATA_WIDTH-12){1'b0}}, mip_meip_reg, 3'b000, mip_mtip_reg, 3'b000, mip_msip_reg, 3'b000};

    assign mie_bits   = mie_reg;
    assign global_mie = mstatus_reg[`MSTATUS_MIE_BIT];

    // -------------------------------------------------------------------
    // STEP 0 -- rs1 / zimm select mux.
    // Picks the CSR write-source operand based on csr_imm_sel:
    //   csr_imm_sel = 0  ->  use rd_1   (CSRRW / CSRRS / CSRRC)
    //   csr_imm_sel = 1  ->  use zimm   (CSRRWI / CSRRSI / CSRRCI), zero-extended
    // -------------------------------------------------------------------
    wire [DATA_WIDTH-1:0] csr_wdata_in =
        csr_imm_sel ? {{(DATA_WIDTH-REG_ADDR_W){1'b0}}, zimm} : rd_1;

    // -------------------------------------------------------------------
    // STEP 1 -- Read the currently-addressed CSR (combinational mux).
    // -------------------------------------------------------------------
    reg [DATA_WIDTH-1:0] csr_current_value;
    always @(*) begin
        case (csr_addr)
            `ADDR_MSTATUS  : csr_current_value = mstatus_reg;
            `ADDR_MIE      : csr_current_value = mie_reg;
            `ADDR_MTVEC    : csr_current_value = mtvec_reg;
            `ADDR_MSCRATCH : csr_current_value = mscratch_reg;
            `ADDR_MEPC     : csr_current_value = mepc_reg;
            `ADDR_MCAUSE   : csr_current_value = mcause_reg;
            `ADDR_MTVAL    : csr_current_value = mtval_reg;
            `ADDR_MIP      : csr_current_value = mip_value;
            default        : csr_current_value = {DATA_WIDTH{1'b0}};
        endcase
        csr_rdata = csr_current_value;
    end

    // -------------------------------------------------------------------
    // STEP 2 -- Compute the CSR's NEW value (write / set / clear).
    // -------------------------------------------------------------------
    reg [DATA_WIDTH-1:0] csr_next_value;
    always @(*) begin
        case (csr_operation)
            `CSR_OP_WRITE : csr_next_value = csr_wdata_in;
            `CSR_OP_SET   : csr_next_value = csr_current_value |  csr_wdata_in;
            `CSR_OP_CLEAR : csr_next_value = csr_current_value & ~csr_wdata_in;
            default       : csr_next_value = csr_current_value;
        endcase
    end

    // -------------------------------------------------------------------
    // STEP 3 -- mret / trap target addresses (direct + vectored modes).
    // -------------------------------------------------------------------
    wire trap_entry_active = exception_taken | interrupt_taken;
    wire [DATA_WIDTH-1:0] trap_cause_code =
         interrupt_taken ? {{(DATA_WIDTH-4){1'b0}}, interrupt_code}
                          : {{(DATA_WIDTH-4){1'b0}}, exception_code};

    wire [DATA_WIDTH-1:0] trap_handler_base = {mtvec_reg[DATA_WIDTH-1:2], 2'b00}; // strip MODE bits
    wire                  is_vectored_mode  = mtvec_reg[`MTVEC_MODE_BIT];

    always @(*) begin
        mret_pc = mepc_reg;   // mret always resumes exactly where the trap saved us

        if (is_vectored_mode && interrupt_taken)
            // vectored interrupts only: hardware jumps to a per-cause table slot
            trap_pc = trap_handler_base + (trap_cause_code << 2);
        else
            // direct mode, or any exception (exceptions never vector):
            // everything lands on the single handler entry point
            trap_pc = trap_handler_base;
    end

    // -------------------------------------------------------------------
    // STEP 4 -- Sequential (clocked) state update.
    // Priority, highest first: reset > trap entry > mret > CSR write.
    // -------------------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            mstatus_reg  <= {DATA_WIDTH{1'b0}};
            mie_reg      <= {DATA_WIDTH{1'b0}};
            mtvec_reg    <= {DATA_WIDTH{1'b0}};
            mscratch_reg <= {DATA_WIDTH{1'b0}};
            mepc_reg     <= {DATA_WIDTH{1'b0}};
            mcause_reg   <= {DATA_WIDTH{1'b0}};
            mtval_reg    <= {DATA_WIDTH{1'b0}};
            mip_msip_reg <= 1'b0;
            mip_mtip_reg <= 1'b0;
            mip_meip_reg <= 1'b0;
        end
        else begin
            // hardware-driven pending bits -- always tracking the IRQ lines
            mip_msip_reg <= irq_software;
            mip_mtip_reg <= irq_timer;
            mip_meip_reg <= irq_external;

            if (trap_entry_active) begin
                mepc_reg                        <= pc_location;
                mcause_reg                      <= {interrupt_taken, {(DATA_WIDTH-1){1'b0}}} | trap_cause_code;
                mtval_reg                       <= mtval_data;
                mstatus_reg[`MSTATUS_MPIE_BIT]  <= mstatus_reg[`MSTATUS_MIE_BIT];
                mstatus_reg[`MSTATUS_MIE_BIT]   <= 1'b0;
            end
            else if (mret) begin
                mstatus_reg[`MSTATUS_MIE_BIT]   <= mstatus_reg[`MSTATUS_MPIE_BIT];
                mstatus_reg[`MSTATUS_MPIE_BIT]  <= 1'b1;
            end
            else if (csr_enable) begin
                case (csr_addr)
                    `ADDR_MSTATUS  : mstatus_reg  <= csr_next_value;
                    `ADDR_MIE      : mie_reg      <= csr_next_value;
                    `ADDR_MTVEC    : begin
                        mtvec_reg[DATA_WIDTH-1:2] <= csr_next_value[DATA_WIDTH-1:2];
                        mtvec_reg[1]              <= 1'b0;                    // reserved modes (10/11) disallowed
                        mtvec_reg[0]              <= csr_next_value[0];       // 0=direct, 1=vectored
                    end
                    `ADDR_MSCRATCH : mscratch_reg <= csr_next_value;
                    `ADDR_MEPC     : mepc_reg     <= {csr_next_value[DATA_WIDTH-1:2], 2'b00};
                    `ADDR_MCAUSE   : mcause_reg   <= csr_next_value;
                    `ADDR_MTVAL    : mtval_reg    <= csr_next_value;
                    default        : ; // unimplemented CSR address -> no-op
                endcase
            end
        end
    end

endmodule
