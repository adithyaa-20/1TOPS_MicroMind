vcs -full64 \
    -sverilog \
    -timescale=1ns/1ps \
    -debug_access+all \
    imem_model.sv \
    dmem_model.sv \
    core_sanity_tb.sv \
    -l compile.log
./simv -l sim.log
