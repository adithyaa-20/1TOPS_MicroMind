//==================================================
// FSM coverage waivers for DataBus_AXI4Lite::state
//
// Waived transitions: READ_ADDR->IDLE (1->0), WRITE_REQ->IDLE (3->0)
//
// Justification: these two transitions are only reachable via an
// asynchronous reset (negedge rst_n) interrupting an in-flight read or
// write transaction. Functional correctness of both transitions is
// confirmed via $display trace in fsm_reset_read_test / fsm_reset_write_test
// (see sim_fsm_reset_read.log / sim_fsm_reset_write.log):
//   fsm_reset_read_test:  dut.state 1 (READ_ADDR) -> 0 (IDLE) on forced
//                         async reset, t=65 -> t=85
//   fsm_reset_write_test: dut.state 3 (WRITE_REQ) -> 0 (IDLE) on forced
//                         async reset, t=65 -> t=85
// The FSM coverage extractor only credits transitions sampled on the
// FSM's declared primary clock edge (posedge clk), not the async-reset
// edge (negedge rst_n) of the same always block, so these arcs cannot
// be credited by directed/random stimulus alone despite being
// functionally exercised and verified correct.
//==================================================

CHECKSUM: "2519375824 896437994"

ANNOTATION: "ModuleName: DataBus_AXI4Lite"
INSTANCE: DataBus_AXI4Lite_tb_top.dut

ANNOTATION: "FileName: /home/tops/1TOPS_MicroMind/block_level/data_bus/DataBus_AXI4Lite.v, LineNumber: 237"
Fsm state "896437994"
Transition READ_ADDR->IDLE "1->0"
Transition WRITE_REQ->IDLE "3->0"
