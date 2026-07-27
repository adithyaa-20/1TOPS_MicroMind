// Justified GROUP coverage exclusions - DataBus_AXI4Lite

ANNOTATION: "DataBus_AXI4Lite_coverage.sv"
covergroup_instance "$unit::DataBus_AXI4Lite_tb_top.me.obj.cg01_fsm_state"
     coveritem "cg01_fsm_state_cc"
             bins {{"fault","write_resp","write_req","read_data","read_addr"}, {"read","write","both"}}
             bins {{"illegal_6","illegal_7"}, {"none","read","write","both"}}

ANNOTATION: "DataBus_AXI4Lite_coverage.sv"
covergroup_instance "$unit::DataBus_AXI4Lite_tb_top.me.obj.cg04_axi_resp"
     coveritem "cg04_axi_resp_cc"
             bins {{"okay","slverr","decerr","exokay"}, {"write_txn"}}

ANNOTATION: "DataBus_AXI4Lite_coverage.sv"
covergroup_instance "$unit::DataBus_AXI4Lite_tb_top.me.obj.cg02_access_size_align"
     coveritem "cg02_access_size_align_cc"
             bins {{"byte_acc"}, {"misaligned"}}

ANNOTATION: "DataBus_AXI4Lite_coverage.sv"
covergroup_instance "$unit::DataBus_AXI4Lite_tb_top.me.obj.cg02_access_size_align"
     coveritem "cg02_access_size_align_cc_0"
             bins {{"misaligned"}, {"fault","non_fault"}}

ANNOTATION: "DataBus_AXI4Lite_coverage.sv"
covergroup_instance "$unit::DataBus_AXI4Lite_tb_top.me.obj.cg05_aw_w_order"
     coveritem "cg05_aw_w_order_cc"
             bins {{"same_cycle"}, {"long_l","short_l"}}
             bins {{"w_first","aw_first"}, {"zero"}}

ANNOTATION: "DataBus_AXI4Lite_coverage.sv"
covergroup_instance "$unit::DataBus_AXI4Lite_tb_top.me.obj.cg04_axi_resp"
     coveritem "cg04_axi_resp_cc_0"
             bins {{"okay","slverr","decerr","exokay"}, {"read_txn"}}

ANNOTATION: "DataBus_AXI4Lite_coverage.sv"
covergroup_instance "$unit::DataBus_AXI4Lite_tb_top.me.obj.cg01_fsm_state"
     coveritem "cp_state"
             bins illegal_6
             bins illegal_7
