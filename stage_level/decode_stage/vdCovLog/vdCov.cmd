verdiWindowResize -win $_vdCoverage_1 "90" "202" "2161" "1228"
gui_set_pref_value -category {coveragesetting} -key {geninfodumping} -value 1
gui_exclusion -set_force true
gui_assert_mode -mode flat
gui_class_mode -mode hier
gui_excl_mgr_flat_list -on  0
gui_covdetail_select -id  CovDetail.1   -name   Line
verdiWindowWorkMode -win $_vdCoverage_1 -coverageAnalysis
gui_open_cov  -hier coverage_report.vdb -testdir {} -test {coverage_report/decode_stage_directed_test_seed1 coverage_report/decode_stage_random_test_seed1 coverage_report/decode_stage_corner_test_seed1 coverage_report/decode_stage_rtype_illegal_fn7_test_seed1 coverage_report/decode_stage_remaining_default_test_seed1 coverage_report/decode_stage_missing_instr_test_seed1 coverage_report/decode_stage_coverage_closure_test_seed1} -merge MergedTest -db_max_tests 10 -fsm transition
vdCovExit -noprompt
CoverageTable.1 -list covtblInstancesList { tb_top   }
gui_list_expand -id  CoverageTable.1   -list {covtblInstancesList} tb_top
gui_list_expand -id CoverageTable.1   tb_top
gui_list_action -id  CoverageTable.1 -list {covtblInstancesList} tb_top  -column {} 
gui_list_action -id  CoverageTable.1 -list {covtblInstancesList} tb_top  -column {} 
gui_covtable_show -show  { Function Groups } -id  CoverageTable.1  -test  MergedTest
verdiWindowResize -win $_vdCoverage_1 -100 "9" "2161" "1211"
gui_list_action -id  CoverageTable.1 -list {covtblInstancesList} tb_top  -column {} 
gui_list_action -id  CoverageTable.1 -list {covtblInstancesList} tb_top  -column {} 
gui_list_select -id CoverageTable.1 -list covtblInstancesList { tb_top   }
gui_list_select -id CoverageTable.1 -list covtblInstancesList { tb_top.dut   }
gui_list_expand -id  CoverageTable.1   -list {covtblInstancesList} tb_top.dut
gui_list_expand -id CoverageTable.1   tb_top.dut
gui_list_action -id  CoverageTable.1 -list {covtblInstancesList} tb_top.dut  -column {Toggle} 
gui_list_action -id  CoverageTable.1 -list {covtblInstancesList} tb_top.dut  -column {} 
gui_list_action -id  CoverageTable.1 -list {covtblInstancesList} tb_top.dut  -column {} 
gui_list_select -id CoverageTable.1 -list covtblFGroupsList { /decode_stage_pkg::decode_stage_coverage::cg_decode_stage   }
gui_list_expand -id  CoverageTable.1   -list {covtblFGroupsList} /decode_stage_pkg::decode_stage_coverage::cg_decode_stage
gui_list_expand -id CoverageTable.1   /decode_stage_pkg::decode_stage_coverage::cg_decode_stage
gui_list_action -id  CoverageTable.1 -list {covtblFGroupsList} /decode_stage_pkg::decode_stage_coverage::cg_decode_stage  -column {Group} 
gui_list_sort -id  CoverageTable.1   -list {covtblFGroupsList} -descending  {Group}
gui_covtable_show -show  { Module List } -id  CoverageTable.1  -test  MergedTest
gui_covtable_show -show  { Function Groups } -id  CoverageTable.1  -test  MergedTest
gui_covtable_show -show  { Function Groups } -id  CoverageTable.1  -test  MergedTest
gui_list_select -id CoverageTable.1 -list covtblFGroupsList { /decode_stage_pkg::decode_stage_coverage::cg_decode_stage  decode_stage_pkg::decode_stage_coverage::cg_decode_stage.cp_op_code_id   }
gui_list_action -id  CoverageTable.1 -list {covtblFGroupsList} decode_stage_pkg::decode_stage_coverage::cg_decode_stage.cp_op_code_id  -column {} 
gui_summarybar_goto -id  CovSrc.1   178
gui_summarybar_goto -id  CovSrc.1   242
gui_list_action -id  CovDetail.1 -list {covergroup} decode_stage_pkg::decode_stage_coverage::cg_decode_stage.cp_op_code_id  -type {Cover Group}
gui_covtable_show -show  { Design Hierarchy } -id  CoverageTable.1  -test  MergedTest
gui_covtable_show -show  { Module List } -id  CoverageTable.1  -test  MergedTest
gui_list_action -id  CovDetail.1 -list {covergroup} decode_stage_pkg::decode_stage_coverage::cg_decode_stage.cp_op_code_id  -type {Cover Group}
gui_covtable_show -show  { Function Groups } -id  CoverageTable.1  -test  MergedTest
gui_covtable_show -show  { Function Groups } -id  CoverageTable.1  -test  MergedTest
gui_src_highlight_item -id CovSrc.1 -lfrom 16 -idxfrom 8 -fileIdFrom 0 -lto 16 -idxto 21 -fileIdTo 0 -selection {cp_op_code_id} -selectionId 0 -replace 0
gui_list_select -id CovDetail.1 -list covergroup { decode_stage_pkg::decode_stage_coverage::cg_decode_stage.cp_op_code_id   } -type { {Cover Group}  }
gui_list_action -id  CovDetail.1 -list {covergroup} decode_stage_pkg::decode_stage_coverage::cg_decode_stage.cp_op_code_id  -type {Cover Group}
vdCovExit -noprompt
