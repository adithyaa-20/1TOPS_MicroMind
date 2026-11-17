###################################################################

# Created by write_sdc on Wed Oct 14 10:08:04 2026

###################################################################
set sdc_version 2.1

set_units -time ns -resistance MOhm -capacitance fF -voltage V -current uA
set_wire_load_mode top
set_wire_load_model -name 16000 -library saed32rvt_tt0p85v125c
set_max_fanout 20 [current_design]
set_max_transition 0.3 [current_design]
set_ideal_network [get_ports rst_n]
create_clock [get_ports clk]  -name sys_clk  -period 5  -waveform {0 2.5}
set_clock_uncertainty 0.15  [get_clocks sys_clk]
set_clock_transition -min -fall 0.05 [get_clocks sys_clk]
set_clock_transition -min -rise 0.05 [get_clocks sys_clk]
set_clock_transition -max -fall 0.05 [get_clocks sys_clk]
set_clock_transition -max -rise 0.05 [get_clocks sys_clk]
set_false_path   -from [get_ports rst_n]
set_false_path   -to [list [get_ports {o_pc[31]}] [get_ports {o_pc[30]}] [get_ports            \
{o_pc[29]}] [get_ports {o_pc[28]}] [get_ports {o_pc[27]}] [get_ports           \
{o_pc[26]}] [get_ports {o_pc[25]}] [get_ports {o_pc[24]}] [get_ports           \
{o_pc[23]}] [get_ports {o_pc[22]}] [get_ports {o_pc[21]}] [get_ports           \
{o_pc[20]}] [get_ports {o_pc[19]}] [get_ports {o_pc[18]}] [get_ports           \
{o_pc[17]}] [get_ports {o_pc[16]}] [get_ports {o_pc[15]}] [get_ports           \
{o_pc[14]}] [get_ports {o_pc[13]}] [get_ports {o_pc[12]}] [get_ports           \
{o_pc[11]}] [get_ports {o_pc[10]}] [get_ports {o_pc[9]}] [get_ports {o_pc[8]}] \
[get_ports {o_pc[7]}] [get_ports {o_pc[6]}] [get_ports {o_pc[5]}] [get_ports   \
{o_pc[4]}] [get_ports {o_pc[3]}] [get_ports {o_pc[2]}] [get_ports {o_pc[1]}]   \
[get_ports {o_pc[0]}] [get_ports {o_rd[4]}] [get_ports {o_rd[3]}] [get_ports   \
{o_rd[2]}] [get_ports {o_rd[1]}] [get_ports {o_rd[0]}] [get_ports o_reg_wr]    \
[get_ports {o_result[31]}] [get_ports {o_result[30]}] [get_ports               \
{o_result[29]}] [get_ports {o_result[28]}] [get_ports {o_result[27]}]          \
[get_ports {o_result[26]}] [get_ports {o_result[25]}] [get_ports               \
{o_result[24]}] [get_ports {o_result[23]}] [get_ports {o_result[22]}]          \
[get_ports {o_result[21]}] [get_ports {o_result[20]}] [get_ports               \
{o_result[19]}] [get_ports {o_result[18]}] [get_ports {o_result[17]}]          \
[get_ports {o_result[16]}] [get_ports {o_result[15]}] [get_ports               \
{o_result[14]}] [get_ports {o_result[13]}] [get_ports {o_result[12]}]          \
[get_ports {o_result[11]}] [get_ports {o_result[10]}] [get_ports               \
{o_result[9]}] [get_ports {o_result[8]}] [get_ports {o_result[7]}] [get_ports  \
{o_result[6]}] [get_ports {o_result[5]}] [get_ports {o_result[4]}] [get_ports  \
{o_result[3]}] [get_ports {o_result[2]}] [get_ports {o_result[1]}] [get_ports  \
{o_result[0]}]]
