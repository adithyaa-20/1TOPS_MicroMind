# ================================================================
# sample.sdc
# RiscvTop - RV32IM Processor
# Clock: 5.0 ns (200 MHz) -- unchanged
# ================================================================


# ================================================================
# CLOCK
# ================================================================
create_clock -name sys_clk -period 5.0 [get_ports clk]

set_clock_uncertainty 0.15 [get_clocks sys_clk]
set_clock_transition  0.05 [get_clocks sys_clk]


# ================================================================
# RESET (asynchronous, not timed at synthesis)
# ================================================================
set_false_path -from [get_ports rst_n]
set_ideal_network [get_ports rst_n]


# ================================================================
# INTERRUPTS
# No synchronizer in the RTL, and irq_* feed TrapHandler -> trap_taken
# -> pc_src combinationally, so they are timed like normal inputs.
# After 2-flop synchronizers are added, replace the three
# set_input_delay lines below with:
#   set_false_path -from [get_ports {irq_external irq_timer irq_software}]
# ================================================================
set_input_delay -max 1.5 -min 0.0 -clock sys_clk [get_ports irq_external]
set_input_delay -max 1.5 -min 0.0 -clock sys_clk [get_ports irq_timer]
set_input_delay -max 1.5 -min 0.0 -clock sys_clk [get_ports irq_software]


# ================================================================
# INPUT DELAYS (AXI responses)
# ================================================================
set_input_delay -max 1.5 -min 0.0 -clock sys_clk [get_ports instr_resp_i*]
set_input_delay -max 1.5 -min 0.0 -clock sys_clk [get_ports data_resp_i*]


# ================================================================
# OUTPUT DELAYS (AXI requests)
# ================================================================
set_output_delay -max 1.5 -min 0.0 -clock sys_clk [get_ports instr_req_o*]
set_output_delay -max 1.5 -min 0.0 -clock sys_clk [get_ports data_req_o*]


# ================================================================
# VERIFICATION-ONLY TAPS (not part of the SoC interface)
# ================================================================
set_false_path -to [get_ports {o_pc[*] o_rd[*] o_reg_wr o_result[*]}]


# ================================================================
# DESIGN RULE CONSTRAINTS
# ================================================================
set_max_fanout     20  [current_design]
set_max_transition 0.3 [current_design]
