ifndef test
override test = UartBaudRate9600Test
endif
ifndef uvm_verbosity
override uvm_verbosity = UVM_MEDIUM
endif
ifndef seed
override seed = 1
endif

FILELIST = /home/tops/1TOPS_MicroMind/soc_integration/tb/sim/SocUartCompile.f

INCDIR = \
	+incdir+/home/tops/1TOPS_MicroMind/soc_integration/rtl/include \
	+incdir+/home/tops/1TOPS_MicroMind/soc_integration/rtl/include/apb \
	+incdir+/home/tops/1TOPS_MicroMind/soc_integration/rtl/include/axi \
	+incdir+/home/tops/1TOPS_MicroMind/soc_integration/rtl/include/register_interface \
	+incdir+/home/tops/1TOPS_MicroMind/common_cells/include \
	+incdir+/home/tops/1TOPS_MicroMind/common_cells/include/common_cells \
	+incdir+/home/tops/1TOPS_MicroMind/soc_integration/rtl/include/obi \
	+incdir+/home/tops/1TOPS_MicroMind/obi/include \
	+incdir+/home/tops/1TOPS_MicroMind/soc_integration/rtl/peripherals/uart/obi/include \
	+incdir+/home/tops/1TOPS_MicroMind/soc_integration/tb/uart/src/hvlTop/uartTxAgent/uartTxSequences \
	+incdir+/home/tops/1TOPS_MicroMind/soc_integration/tb/uart/src/hvlTop/uartTxAgent \
	+incdir+/home/tops/1TOPS_MicroMind/soc_integration/tb/uart/src/hvlTop/uartEnv/virtualSequencer \
	+incdir+/home/tops/1TOPS_MicroMind/soc_integration/tb/uart/src/hvlTop/tb/uartVirtualSequences \
	+incdir+/home/tops/1TOPS_MicroMind/soc_integration/tb/uart/src/hvlTop/uartEnv \
	+incdir+/home/tops/1TOPS_MicroMind/soc_integration/tb/uart/src/hvlTop/uartRxAgent \
	+incdir+/home/tops/1TOPS_MicroMind/soc_integration/tb/uart/src/hvlTop/uartRxAgent/uartRxSequences \
	+incdir+/home/tops/1TOPS_MicroMind/soc_integration/tb/uart/src/hvlTop/tb

compile:
	rm -rf simv csrc *.log *.daidir
	vcs -full64 \
	-sverilog \
	-ntb_opts uvm-1.2 \
	+acc \
	-xlrm \
	-permissive \
	-timescale=1ns/1ps \
	$(INCDIR) \
	-f $(FILELIST) \
	-top tb_top \
	-l compile.log \
	-debug_access+all
	@grep -E "^Error|^Warning" compile.log || echo "Compile clean"

simulate:
	mkdir -p $(test)
	./simv \
	+UVM_TESTNAME=$(test) \
	+UVM_VERBOSITY=$(uvm_verbosity) \
	+UVM_TIMEOUT=500000000000,YES \
	+ntb_random_seed=$(seed) \
	-assert disable_all \
	-cm_dir $(test)/$(test).vdb \
	-l $(test)/$(test).log
	@echo "Test : $(test)"
	@echo "Log  : $(test)/$(test).log"

clean:
	rm -rf simv csrc *.log *.daidir *.vcd Uart*Test*
