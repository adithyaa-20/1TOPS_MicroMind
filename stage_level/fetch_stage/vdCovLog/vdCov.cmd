verdiWindowResize -win $_vdCoverage_1 "510" "190" "900" "700"
gui_set_pref_value -category {coveragesetting} -key {geninfodumping} -value 1
gui_exclusion -set_force true
gui_assert_mode -mode flat
gui_class_mode -mode hier
gui_excl_mgr_flat_list -on  0
gui_covdetail_select -id  CovDetail.1   -name   Line
verdiWindowWorkMode -win $_vdCoverage_1 -coverageAnalysis
gui_open_cov  -hier coverage_report.vdb -testdir {} -test {coverage_report/FetchStage_base_test_seed1 coverage_report/FetchStage_redirect_test_seed1 coverage_report/FetchStage_fetch_latency_test_seed1 coverage_report/FetchStage_buffer_test_seed1 coverage_report/FetchStage_flush_test_seed1 coverage_report/FetchStage_stall_test_seed1 coverage_report/FetchStage_fault_test_seed1 coverage_report/FetchStage_stress_test_seed1 coverage_report/FetchStage_reset_test_seed1 coverage_report/FetchStage_illegal_state_test_seed1} -merge MergedTest -db_max_tests 10 -fsm transition
gui_list_select -id CoverageTable.1 -list covtblInstancesList { FetchStage_tb_top   }
gui_list_expand -id  CoverageTable.1   -list {covtblInstancesList} FetchStage_tb_top
gui_list_expand -id CoverageTable.1   FetchStage_tb_top
gui_list_action -id  CoverageTable.1 -list {covtblInstancesList} FetchStage_tb_top  -column {} 
gui_list_action -id  CoverageTable.1 -list {covtblInstancesList} FetchStage_tb_top  -column {} 
vdCovExit -noprompt
