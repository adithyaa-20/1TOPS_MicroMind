//------------------------------------------------------------------------
// PrefetchBuffer_if.sv
// Interface encapsulating all DUT I/O for PrefetchBuffer.
// Also carries whitebox taps (wr_ptr, rd_ptr, count) driven from tb_top
// via continuous assign from the DUT internals. These are used only by
// the coverage collector and assertion bind module - they are NOT driven
// by any driver/sequence.
//------------------------------------------------------------------------
interface PrefetchBuffer_if (input bit clk);

    // DUT inputs
    logic        rst_n;
    logic        flush_buffer;
    logic [31:0] PC_Current;
    logic [31:0] instr_fetch_out;
    logic        fetch_valid;
    logic        read_enable;

    // DUT outputs
    logic        Buffer_full;
    logic        Buffer_Empty_in;
    logic [31:0] inst_out_in;
    logic [31:0] PC_out_in;

    // Whitebox taps (assigned in tb_top from dut.<signal>)
    logic [1:0]  wb_wr_ptr;
    logic [1:0]  wb_rd_ptr;
    logic [2:0]  wb_count;

endinterface : PrefetchBuffer_if
