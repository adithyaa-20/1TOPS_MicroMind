simSetSimulator "-vcssv" -exec \
           "/home/tops/1TOPS_MicroMind/stage_level/fetch_stage/simv_if_stage" \
           -args \
           "+UVM_TESTNAME=FetchStage_axi_protocol_viol_test +ntb_random_seed=1 -cm line+cond+fsm+branch+tgl -cm_dir coverage_report -cm_name FetchStage_axi_protocol_viol_test_seed1 -cm_hier ./cov.cfg"
debImport "-dbdir" \
          "/home/tops/1TOPS_MicroMind/stage_level/fetch_stage/simv_if_stage.daidir"
debLoadSimResult /home/tops/1TOPS_MicroMind/stage_level/fetch_stage/wave.fsdb
wvCreateWindow
verdiWindowResize -win $_Verdi_1 "446" "126" "900" "700"
verdiSetActWin -dock widgetDock_MTB_SOURCE_TAB_1
verdiSetActWin -win $_nWave2
wvSelectGroup -win $_nWave2 {G1}
srcHBSelect "FetchStage_tb_top" -win $_nTrace1
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSetCursor -win $_nWave2 28719.993103
srcHBSelect "FetchStage_tb_top" -win $_nTrace1
verdiSetActWin -dock widgetDock_<Inst._Tree>
srcSetScope "FetchStage_tb_top" -delim "." -win $_nTrace1
srcHBSelect "FetchStage_tb_top" -win $_nTrace1
wvSelectGroup -win $_nWave2 {G1}
verdiSetActWin -win $_nWave2
srcHBSelect "FetchStage_tb_top" -win $_nTrace1
verdiSetActWin -dock widgetDock_<Inst._Tree>
wvSelectGroup -win $_nWave2 {G1}
verdiSetActWin -win $_nWave2
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvSelectGroup -win $_nWave2 {G1}
wvZoom -win $_nWave2 5199.000000 5808.537931
wvZoom -win $_nWave2 5250.475248 5296.625469
wvSelectGroup -win $_nWave2 {G1}
wvSetCursor -win $_nWave2 5274.719569
wvZoomAll -win $_nWave2
srcHBSelect "FetchStage_tb_top.dut" -win $_nTrace1
srcSetScope "FetchStage_tb_top.dut" -delim "." -win $_nTrace1
srcHBSelect "FetchStage_tb_top.dut" -win $_nTrace1
verdiSetActWin -dock widgetDock_<Inst._Tree>
srcHBSelect "FetchStage_tb_top.dut" -win $_nTrace1
srcSetScope "FetchStage_tb_top.dut" -delim "." -win $_nTrace1
srcHBSelect "FetchStage_tb_top.dut" -win $_nTrace1
srcHBSelect "FetchStage_tb_top.dut" -win $_nTrace1
srcHBSelect "FetchStage_tb_top.dut" -win $_nTrace1
srcSetScope "FetchStage_tb_top.dut" -delim "." -win $_nTrace1
srcHBSelect "FetchStage_tb_top.dut" -win $_nTrace1
srcHBSelect "FetchStage_tb_top.dut" -win $_nTrace1
srcSetScope "FetchStage_tb_top.dut" -delim "." -win $_nTrace1
srcHBSelect "FetchStage_tb_top.dut" -win $_nTrace1
srcHBSelect "FetchStage_tb_top.dut" -win $_nTrace1
srcSetScope "FetchStage_tb_top.dut" -delim "." -win $_nTrace1
srcHBSelect "FetchStage_tb_top.dut" -win $_nTrace1
srcHBSelect "FetchStage_tb_top.dut" -win $_nTrace1
srcSetScope "FetchStage_tb_top.dut" -delim "." -win $_nTrace1
srcHBSelect "FetchStage_tb_top.dut" -win $_nTrace1
srcHBSelect "FetchStage_tb_top.dut" -win $_nTrace1
srcSetScope "FetchStage_tb_top.dut" -delim "." -win $_nTrace1
srcHBSelect "FetchStage_tb_top.dut" -win $_nTrace1
srcHBSelect "FetchStage_tb_top.dut" -win $_nTrace1
srcSetScope "FetchStage_tb_top.dut" -delim "." -win $_nTrace1
srcHBSelect "FetchStage_tb_top.dut" -win $_nTrace1
srcSetScope "FetchStage_tb_top.dut" -delim "." -win $_nTrace1
srcHBSelect "FetchStage_tb_top.dut" -win $_nTrace1
srcHBSelect "FetchStage_tb_top.dut" -win $_nTrace1
srcSetScope "FetchStage_tb_top.dut" -delim "." -win $_nTrace1
srcHBSelect "FetchStage_tb_top.dut" -win $_nTrace1
srcHBSelect "FetchStage_tb_top.dut" -win $_nTrace1
srcSetScope "FetchStage_tb_top.dut" -delim "." -win $_nTrace1
srcHBSelect "FetchStage_tb_top.dut" -win $_nTrace1
verdiSetActWin -win $_nWave2
verdiSetActWin -dock widgetDock_<Inst._Tree>
srcDeselectAll -win $_nTrace1
verdiSetActWin -dock widgetDock_MTB_SOURCE_TAB_1
debImport \
          "/home/tops/1TOPS_MicroMind/stage_level/fetch_stage/InstructionFetchUnit.v" \
          "/home/tops/1TOPS_MicroMind/stage_level/fetch_stage/Pc.v" \
          "/home/tops/1TOPS_MicroMind/stage_level/fetch_stage/PrefetchBuffer.v" \
          -path {/home/tops/1TOPS_MicroMind/stage_level/fetch_stage}
nsMsgSwitchTab -tab general
debLoadSimResult /home/tops/1TOPS_MicroMind/stage_level/fetch_stage/wave.fsdb
srcHBSelect "Pc" -win $_nTrace1
srcSetScope "Pc" -delim "." -win $_nTrace1
verdiSetActWin -dock widgetDock_<Inst._Tree>
srcHBSelect "Pc" -win $_nTrace1
srcHBSelect "InstructionFetchUnit" -win $_nTrace1
srcHBDrag -win $_nTrace1
wvCreateWindow
wvSelectGroup -win $_nWave3 {G1}
wvSelectGroup -win $_nWave3 {G1}
wvSetCursor -win $_nWave3 0.000000
wvSelectGroup -win $_nWave3 {G1}
wvSetFileTimeRange -win $_nWave3 -time_unit 1p 0 255000
debExit
