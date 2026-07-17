################################################################################
#This is an internally genertaed by spyglass to populate Waiver Info for Reports
#Note:Spyglass does not support any perl routine like "spyDecompileWaiverInfo"
#     The routine is purely for internal usage of spyglass
################################################################################


use SpyGlass;

spyClearWaiverHashInPerl(0);

spyComputeWaivedViolCount("totalWaivedViolationCount"=>'5',
                          "totalGeneratedCount"=>'0',
                          "totalReportCount"=>'0'
                         );

spyDecompileWaiverInfo("waive_cmd_id"=>'1',
                       "waiverCmd"=>'q%waive -file_line {InstructionFetchUnit.v}  {94}  -rule {  {W415a}  }  -comment "flush_pending assigned in mutually exclusive FSM case branches, no functional conflict" %',
                       "-file_line"=>'InstructionFetchUnit.v 94',
                       "-rule"=>'W415a',
                       "-comment"=>'"flush_pending assigned in mutually exclusive FSM case branches, no functional conflict"',
                       "violations_waived"=>'',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"./FetchStage/FetchStage/lint/lint_rtl/FetchStage_waiver_file.awl"',
                       "waiverline"=>'11'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'2',
                       "waiverCmd"=>'q%waive -file_line {InstructionFetchUnit.v}  {98}  -rule {  {W415a}  }  -comment "flush_pending assigned in mutually exclusive FSM case branches, no functional conflict" %',
                       "-file_line"=>'InstructionFetchUnit.v 98',
                       "-rule"=>'W415a',
                       "-comment"=>'"flush_pending assigned in mutually exclusive FSM case branches, no functional conflict"',
                       "violations_waived"=>'6',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"./FetchStage/FetchStage/lint/lint_rtl/FetchStage_waiver_file.awl"',
                       "waiverline"=>'12'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'3',
                       "waiverCmd"=>'q%waive -file_line {InstructionFetchUnit.v}  {146}  -rule {  {W415a}  }  -comment "pc_current_o assigned in mutually exclusive if/else branches, no functional conflict" %',
                       "-file_line"=>'InstructionFetchUnit.v 146',
                       "-rule"=>'W415a',
                       "-comment"=>'"pc_current_o assigned in mutually exclusive if/else branches, no functional conflict"',
                       "violations_waived"=>'',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"./FetchStage/FetchStage/lint/lint_rtl/FetchStage_waiver_file.awl"',
                       "waiverline"=>'13'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'4',
                       "waiverCmd"=>'q%waive -file_line {InstructionFetchUnit.v}  {155}  -rule {  {W415a}  }  -comment "pc_current_o assigned in mutually exclusive if/else branches, no functional conflict" %',
                       "-file_line"=>'InstructionFetchUnit.v 155',
                       "-rule"=>'W415a',
                       "-comment"=>'"pc_current_o assigned in mutually exclusive if/else branches, no functional conflict"',
                       "violations_waived"=>'7',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"./FetchStage/FetchStage/lint/lint_rtl/FetchStage_waiver_file.awl"',
                       "waiverline"=>'14'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'5',
                       "waiverCmd"=>'q%waive -file_line {InstructionFetchUnit.v}  {98}  -rule {  {STARC05-2.2.3.3}  }  -comment "flush_pending assigned in mutually exclusive FSM case branches, no functional conflict" %',
                       "-file_line"=>'InstructionFetchUnit.v 98',
                       "-rule"=>'q%STARC05-2.2.3.3%',
                       "-comment"=>'"flush_pending assigned in mutually exclusive FSM case branches, no functional conflict"',
                       "violations_waived"=>'4',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"./FetchStage/FetchStage/lint/lint_rtl/FetchStage_waiver_file.awl"',
                       "waiverline"=>'15'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'6',
                       "waiverCmd"=>'q%waive -file_line {InstructionFetchUnit.v}  {63}  -rule {  {STARC05-2.11.3.1}  }  -comment "Single always block FSM style per project convention" %',
                       "-file_line"=>'InstructionFetchUnit.v 63',
                       "-rule"=>'q%STARC05-2.11.3.1%',
                       "-comment"=>'"Single always block FSM style per project convention"',
                       "violations_waived"=>'5',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"./FetchStage/FetchStage/lint/lint_rtl/FetchStage_waiver_file.awl"',
                       "waiverline"=>'16'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'7',
                       "waiverCmd"=>'q%waive -file_line {Pc.v}  {55}  -rule {  {STARC05-1.3.1.3}  }  -comment "Elaboration-level warning on FIFO array bit, no direct rst_n-to-EN connection found in RTL source, deferred pending schematic trace" %',
                       "-file_line"=>'Pc.v 55',
                       "-rule"=>'q%STARC05-1.3.1.3%',
                       "-comment"=>'"Elaboration-level warning on FIFO array bit, no direct rst_n-to-EN connection found in RTL source, deferred pending schematic trace"',
                       "violations_waived"=>'24',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"./FetchStage/FetchStage/lint/lint_rtl/FetchStage_waiver_file.awl"',
                       "waiverline"=>'17'
                      );

spyWaiversDataCount("totalWaivers"=>'7',
"totalWaiversApplied"=>'7',
"totalWaiversWithRegExp"=>'0',
"totalWaiversWithRuleSpecified"=>'7',
"totalWaiversWithIpSpecified"=>'0',
"totalWaiversWithFileLine"=>'7',
                         );

spyProhibitWaiverRules(                         );

spySetWaivedViolationNumberHash("");

1;
