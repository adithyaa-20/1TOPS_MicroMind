`include "header.vh"

module TrapHandler (
	input wire illegal_inst,
	input wire misalign_load,
	input wire misalign_store,
	input wire load_fault,
 	input wire store_fault,
	input wire instruction_access_fault,
 	input wire [31:0] if_id_pc_out,
	input wire [31:0] id_ex_pc_out,
	input wire [31:0] current_pc,
	input wire [31:0] jalr_pc,
	input wire ecall,
	input wire ebreak,
	input wire irq_external,
	input wire irq_timer,
	input wire irq_software,
	input wire [31:0] inst_out,
	input wire global_mie,
	input wire [31:0] bad_address,
	input wire instruction_address_misalign,
	input wire [31:0] mie_bits,
	output reg trap_flush,	
	output reg trap_taken,
	output reg exception_taken,
	output reg [3:0] exception_code,
	output reg interrupt_taken,
	output reg [3:0] interrupt_code,
	output reg [31:0] pc_location,
	output reg [31:0] mtval_data );
	
	always@(*) begin

		//default values //
		
		trap_taken = 1'd0;
		trap_flush = 1'd0;
		exception_taken = 1'd0;
		exception_code  = `INSTRUCTION_ADDRESS_MISALIGNED;
		interrupt_taken  = 1'd0;
		interrupt_code  = 4'd0;
		pc_location = 32'd0;
		mtval_data = 32'd0;

		// External Interrupt //

	       	if (irq_external == 1'b1 && global_mie == 1'b1 && (mie_bits ==  `MIE || mie_bits == `MEIE))
		begin
			trap_taken = 1'd1;
                	trap_flush = 1'd1;
			exception_taken = 1'd0;
			interrupt_taken = 1'd1;
			interrupt_code = `EXTERNAL_INTERRUPT;
			pc_location = id_ex_pc_out;
			mtval_data = 32'd0;
		end

		// Timer Interrupt //
		
		else if (irq_timer == 1'b1 && global_mie == 1'b1 && (mie_bits ==  `MIE || mie_bits == `MTIE))
		begin
			trap_taken = 1'd1;
                        trap_flush = 1'd1;
                        exception_taken = 1'd0;
                        interrupt_taken = 1'd1;
                        interrupt_code = `TIMER_INTERRUPT;
                        pc_location = id_ex_pc_out;
                        mtval_data = 32'd0;
		end

		// Software Interrupt //
		
		else if (irq_software == 1'b1 && global_mie == 1'b1 && (mie_bits ==  `MIE || mie_bits == `MSIE))
		begin
			trap_taken = 1'd1;
                        trap_flush = 1'd1;
                        exception_taken = 1'd0;
                        interrupt_taken = 1'd1;
                        interrupt_code = `SOFTWARE_INTERRUPT;
                        pc_location = id_ex_pc_out;
                        mtval_data = 32'd0;
		end

		// Instruction Access Fault ----> Occurs when pc tries to fetch an invalid address 
		
		else if (instruction_access_fault == 1'b1)
		begin
			trap_taken = 1'd1;
                	trap_flush = 1'd1;
                	exception_taken = 1'd1;
                	exception_code  = `INSTRUCTION_ACCESS_FAULT;
                	interrupt_taken  = 1'd0;
                	pc_location = id_ex_pc_out;
                	mtval_data = current_pc;
		end

		// Illegal Instruction ----> Occurs when the current instruction is incorrect //
		// (eg : incorrect opcode) 

		else if (illegal_inst == 1'b1)
		begin
			trap_taken = 1'd1;
                        trap_flush = 1'd1;
                        exception_taken = 1'd1;
                        exception_code  = `ILLEGAL_INSTRUCTION;
                        interrupt_taken  = 1'd0;
                        pc_location = id_ex_pc_out;
                        mtval_data = inst_out;
		end

		// Misalign Load ----> Occurs when the data address need to load is not properly aligned // 
		// (eg: for load word -> the address is div by 4) 

		else if (misalign_load == 1'b1)
		begin
			trap_taken = 1'd1;
                        trap_flush = 1'd1;
                        exception_taken = 1'd1;
                        exception_code  = `LOAD_MISALIGNED;
                        interrupt_taken  = 1'd0;
                        pc_location = id_ex_pc_out;
                        mtval_data = bad_address;
		end

		// Misalign Store ----> Occurs when the data address need to store is not properly aligned //                                                               // (eg: for store word instruction -> the address is div by 4) 
		
		else if (misalign_store == 1'b1)
		begin
			trap_taken = 1'd1;
                        trap_flush = 1'd1;
                        exception_taken = 1'd1;
                        exception_code  = `STORE_MISALIGNED;
                        interrupt_taken  = 1'd0;
                        pc_location = id_ex_pc_out;
                        mtval_data = bad_address;
		end

		// Load Fault ----> Occurs when the data is tries to load from a non-reserved memory loaction //
		// (eg: if i need to load a data from a address 1012, where the this address is reserved for boot -> cause load_fault ) 
		
		else if (load_fault == 1'b1)
		begin
			trap_taken = 1'd1;
                        trap_flush = 1'd1;
                        exception_taken = 1'd1;
                        exception_code  = `LOAD_FAULT;
                        interrupt_taken  = 1'd0;
                        pc_location = id_ex_pc_out;
                        mtval_data = bad_address;
		end

		// Store Fault ----> Occurs when the data is tries to store to a non-reserved memory loaction //                                                            // (eg: if i need to store a data to a address 1008, where the this address is reserved for instruction memory -> cause store_fault ) 
		
		else if (store_fault == 1'b1)
                begin
                        trap_taken = 1'd1;
                        trap_flush = 1'd1;
                        exception_taken = 1'd1;
                        exception_code  = `STORE_FAULT;
                        interrupt_taken  = 1'd0;
                        pc_location = id_ex_pc_out;
                        mtval_data = bad_address;
                end

		// Instruction Address Misalign ----> Occurs when the data is tries to load from a non-reserved memory loaction //   
		// (eg: if i need to jump(jalr) to a specific loction 1003 which is an invalid address (not div by 4) -> cause instruction_address_misalign)

		else if (instruction_address_misalign == 1'b1)
                begin
                        trap_taken = 1'd1;
                        trap_flush = 1'd1;
                        exception_taken = 1'd1;
                        exception_code  = `INSTRUCTION_ADDRESS_MISALIGNED;
                        interrupt_taken  = 1'd0;
                        pc_location = id_ex_pc_out;
                        mtval_data = jalr_pc;
                end

		//Ecall ----> if the current instruction is ecall //
		
		else if (ecall == 1'b1)
                begin
                        trap_taken = 1'd1;
                        trap_flush = 1'd1;
                        exception_taken = 1'd1;
                        exception_code  = `ECALL;
                        interrupt_taken  = 1'd0;
                        pc_location = id_ex_pc_out;
                        mtval_data = 32'd0;
                end

		//Ebreak ----> if the current instruction is ebreak //

		else if (ebreak == 1'b1)
                begin
                        trap_taken = 1'd1;
                        trap_flush = 1'd1;
                        exception_taken = 1'd1;
                        exception_code  = `EBREAK;
                        interrupt_taken  = 1'd0;
                        pc_location = id_ex_pc_out;
                        mtval_data = 32'd0;
                end

	end
	
	endmodule








