`ifndef EXTEND_UNIT_ASSERTIONS_SV
`define EXTEND_UNIT_ASSERTIONS_SV

// ============================================================
// FILE    : extend_unit_assertions.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : SVA assertions for the extend_unit block
//           Bound to DUT in tb_top — outside riscv_pkg per
//           project convention (SVA cannot be inside packages)
//
//   A01 — I/JALR type full output check
//   A02 — S-Type full output check
//   A03 — B-Type LSB must be 0
//   A04 — U-Type upper/lower check
//   A05 — J-Type LSB must be 0
//   A06 — J-Type sign extension correct
//   A07 — No X/Z for valid imm_src
//   A08 — Positive sign extension MSB=0
//   A09 — Negative sign extension MSB=1
//   C01-C09 — Coverage points
// ============================================================

module extend_unit_assertions (
    input  logic        clk,
    input  logic [31:7] imm,
    input  logic [2:0]  imm_src,
    input  logic [31:0] imm_ex
);

    import riscv_pkg::*;

    // ── Default clocking ──────────────────────────────────────
    default clocking SVA_CLK @(posedge clk); endclocking

    // ──────────────────────────────────────────────────────────
    // A01 — I-Type and JALR: sign-extend imm[31:20]
    //       imm_ex[31:12] must all equal imm[31]
    //       imm_ex[11:0] must equal imm[31:20]
    // ──────────────────────────────────────────────────────────
    A01_I_TYPE_FULL: assert property (
        (imm_src === `I_TYPE || imm_src === `I_JALR)
            |-> (imm_ex[31:12] === {20{imm[31]}} &&
                 imm_ex[11:0]  === imm[31:20])
    ) else `uvm_error("A01_FAIL",
        $sformatf("A01: I/JALR extension wrong — src=%3b imm=0x%06h imm_ex=0x%08h",
                  imm_src, imm, imm_ex))

    // ──────────────────────────────────────────────────────────
    // A02 — S-Type: sign-extend {imm[31:25], imm[11:7]}
    //       imm_ex[31:12] all equal imm[31]
    //       imm_ex[11:5] = imm[31:25]
    //       imm_ex[4:0]  = imm[11:7]
    // ──────────────────────────────────────────────────────────
    A02_S_TYPE_FULL: assert property (
        (imm_src === `S_TYPE)
            |-> (imm_ex[31:12] === {20{imm[31]}} &&
                 imm_ex[11:5]  === imm[31:25]    &&
                 imm_ex[4:0]   === imm[11:7])
    ) else `uvm_error("A02_FAIL",
        $sformatf("A02: S-TYPE extension wrong — imm=0x%06h imm_ex=0x%08h",
                  imm, imm_ex))

    // ──────────────────────────────────────────────────────────
    // A03 — B-Type LSB must always be 0 (half-word aligned)
    // ──────────────────────────────────────────────────────────
    A03_B_TYPE_LSB_ZERO: assert property (
        (imm_src === `B_TYPE) |-> (imm_ex[0] === 1'b0)
    ) else `uvm_error("A03_FAIL",
        $sformatf("A03: B-TYPE imm_ex[0] is not 0 — imm_ex=0x%08h", imm_ex))

    // ──────────────────────────────────────────────────────────
    // A04 — U-Type LUI and AUIPC:
    //       imm_ex[31:12] must equal imm[31:12]
    //       imm_ex[11:0]  must be 12'b0
    // ──────────────────────────────────────────────────────────
    A04_U_TYPE_FULL: assert property (
        (imm_src === `U_LUI || imm_src === `U_AUIPC)
            |-> (imm_ex[31:12] === imm[31:12] &&
                 imm_ex[11:0]  === 12'b0)
    ) else `uvm_error("A04_FAIL",
        $sformatf("A04: U-TYPE wrong — imm=0x%06h imm_ex=0x%08h",
                  imm, imm_ex))

    // ──────────────────────────────────────────────────────────
    // A05 — J-Type LSB must always be 0 (instruction aligned)
    // ──────────────────────────────────────────────────────────
    A05_J_TYPE_LSB_ZERO: assert property (
        (imm_src === `J_TYPE) |-> (imm_ex[0] === 1'b0)
    ) else `uvm_error("A05_FAIL",
        $sformatf("A05: J-TYPE imm_ex[0] is not 0 — imm_ex=0x%08h", imm_ex))

    // ──────────────────────────────────────────────────────────
    // A06 — J-Type sign extension: imm_ex[31:20] all equal imm[31]
    // ──────────────────────────────────────────────────────────
    A06_J_TYPE_SIGN_EXT: assert property (
        (imm_src === `J_TYPE)
            |-> (imm_ex[31:20] === {12{imm[31]}})
    ) else `uvm_error("A06_FAIL",
        $sformatf("A06: J-TYPE sign ext wrong — imm[31]=%b imm_ex=0x%08h",
                  imm[31], imm_ex))

    // ──────────────────────────────────────────────────────────
    // A07 — No X/Z on imm_ex for any valid imm_src (000 to 110)
    // ──────────────────────────────────────────────────────────
    A07_NO_XZ_OUTPUT: assert property (
        (imm_src inside {`I_TYPE, `S_TYPE, `B_TYPE,
                         `U_LUI,  `U_AUIPC, `J_TYPE, `I_JALR})
            |-> (!$isunknown(imm_ex))
    ) else `uvm_error("A07_FAIL",
        $sformatf("A07: imm_ex is X/Z for valid imm_src=%3b", imm_src))

    // ──────────────────────────────────────────────────────────
    // A08 — Positive sign extension: imm[31]=0 -> imm_ex[31]=0
    //       For all sign-extending types
    // ──────────────────────────────────────────────────────────
    A08_POS_SIGN_EXT: assert property (
        (imm[31] === 1'b0 &&
         imm_src inside {`I_TYPE, `S_TYPE, `B_TYPE, `J_TYPE, `I_JALR})
            |-> (imm_ex[31] === 1'b0)
    ) else `uvm_error("A08_FAIL",
        $sformatf("A08: Positive sign ext wrong — imm_ex[31]=%b for imm[31]=0",
                  imm_ex[31]))

    // ──────────────────────────────────────────────────────────
    // A09 — Negative sign extension: imm[31]=1 -> imm_ex[31]=1
    //       For all sign-extending types
    // ──────────────────────────────────────────────────────────
    A09_NEG_SIGN_EXT: assert property (
        (imm[31] === 1'b1 &&
         imm_src inside {`I_TYPE, `S_TYPE, `B_TYPE, `J_TYPE, `I_JALR})
            |-> (imm_ex[31] === 1'b1)
    ) else `uvm_error("A09_FAIL",
        $sformatf("A09: Negative sign ext wrong — imm_ex[31]=%b for imm[31]=1",
                  imm_ex[31]))

    // ──────────────────────────────────────────────────────────
    // A10 — Combinational: imm_ex must not be X/Z on valid inputs
    //       This is a simple immediate check (no |-> needed)
    //       Checks combinational behavior — no clock latency
    // ──────────────────────────────────────────────────────────
    A10_COMBINATIONAL: assert property (
        !$isunknown(imm_src) && !$isunknown(imm) &&
        (imm_src inside {`I_TYPE, `S_TYPE, `B_TYPE,
                         `U_LUI,  `U_AUIPC, `J_TYPE, `I_JALR})
            |-> !$isunknown(imm_ex)
    ) else `uvm_error("A10_FAIL", "A10: Combinational output X/Z on valid input")

    // ──────────────────────────────────────────────────────────
    // Coverage — each imm_src type fires at least once
    // ──────────────────────────────────────────────────────────
    C01_I_TYPE_SEEN:   cover property (@(posedge clk) (imm_src === `I_TYPE));
    C02_S_TYPE_SEEN:   cover property (@(posedge clk) (imm_src === `S_TYPE));
    C03_B_TYPE_SEEN:   cover property (@(posedge clk) (imm_src === `B_TYPE));
    C04_U_LUI_SEEN:    cover property (@(posedge clk) (imm_src === `U_LUI));
    C05_U_AUIPC_SEEN:  cover property (@(posedge clk) (imm_src === `U_AUIPC));
    C06_J_TYPE_SEEN:   cover property (@(posedge clk) (imm_src === `J_TYPE));
    C07_JALR_SEEN:     cover property (@(posedge clk) (imm_src === `I_JALR));
    C08_SIGN_BIT_NEG:  cover property (@(posedge clk) (imm[31] === 1'b1));
    C09_SIGN_BIT_POS:  cover property (@(posedge clk) (imm[31] === 1'b0));

endmodule : extend_unit_assertions

`endif // EXTEND_UNIT_ASSERTIONS_SV
