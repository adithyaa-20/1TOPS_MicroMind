verdiWindowResize -win $_vdCoverage_1 "510" "190" "900" "700"
gui_set_pref_value -category {coveragesetting} -key {geninfodumping} -value 1
gui_exclusion -set_force true
gui_assert_mode -mode flat
gui_class_mode -mode hier
gui_excl_mgr_flat_list -on  0
gui_covdetail_select -id  CovDetail.1   -name   Line
verdiWindowWorkMode -win $_vdCoverage_1 -coverageAnalysis
gui_open_cov  -hier simv_databus.vdb -testdir {simv_databus_dbg.vdb} -test {simv_databus/databus_regression_v1 simv_databus/exokay_resp_v1 simv_databus/ready_delay_v1 simv_databus/fsm_reset_read_v1 simv_databus/fsm_reset_write_v1 simv_databus_dbg/test} -merge MergedTest -db_max_tests 10 -fsm transition
gui_list_select -id CoverageTable.1 -list covtblInstancesList { DataBus_AXI4Lite_tb_top   }
