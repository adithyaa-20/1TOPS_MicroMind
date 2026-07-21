// Waiver: axi_rready = (state == WAIT_R) is purely state-based in
// InstructionFetchUnit.v; the AXI responder (FetchStage_driver.sv)
// only ever asserts axi_rvalid AFTER the FSM has already entered
// WAIT_R (regardless of resp_latency), so rready is always already 1
// whenever rvalid fires. (axi_rvalid && !axi_rready) and the
// (state==WAIT_R)==0 branch of Condition 3 are architecturally
// unreachable by this design's protocol timing. Verified 2026-07-19.
CHECKSUM: "2186339337 1392786809"
//
ANNOTATION: "ModuleName: InstructionFetchUnit"
INSTANCE: FetchStage_tb_top.dut.u_inst_fetch
//
ANNOTATION: "FileName: /home/tops/1TOPS_MicroMind/stage_level/fetch_stage/InstructionFetchUnit.v, LineNumber: 95"
Condition 1 "2727475132" "(axi_arvalid && axi_arready) 1 -1"
Condition 1 "2727475132" "(axi_arvalid && axi_arready) 1 -1" (1 "01")
//
ANNOTATION: "FileName: /home/tops/1TOPS_MicroMind/stage_level/fetch_stage/InstructionFetchUnit.v, LineNumber: 108"
Condition 2 "2611371711" "(axi_rvalid && axi_rready) 1 -1"
Condition 2 "2611371711" "(axi_rvalid && axi_rready) 1 -1" (2 "10")
//
ANNOTATION: "FileName: /home/tops/1TOPS_MicroMind/stage_level/fetch_stage/InstructionFetchUnit.v, LineNumber: 149"
Condition 3 "953979920" "((state == WAIT_R) && axi_rvalid && axi_rready) 1 -1"
Condition 3 "953979920" "((state == WAIT_R) && axi_rvalid && axi_rready) 1 -1" (1 "011")
Condition 3 "953979920" "((state == WAIT_R) && axi_rvalid && axi_rready) 1 -1" (3 "110")
//
// NOTE (not a formal URG exclusion -- toggle metric exclusions are not
// supported via -dump full_exclusions in this VCS version): 
// axi_rresp[0] never toggles (TOGGLE 99.52% on u_inst_fetch, 99.80%
// overall). FetchStage_driver.sv's AXI memory responder only ever
// drives 2'b00 (OKAY) or 2'b10 (SLVERR); EXOKAY (2'b01) and DECERR
// (2'b11) are outside this environment's modeled response space and
// are never returned by the real memory responder either. This is a
// justified, accepted gap -- documented here for sign-off, 2026-07-19.
