
module InstructionFetchUnit #(
    parameter integer ADDR_WIDTH = 32,
    parameter integer DATA_WIDTH = 32,
    parameter integer STATE_WIDTH = 2
)(
    input  wire                    clk,
    input  wire                    rst_n,

    input  wire [ADDR_WIDTH-1:0]   pc_current,
    input  wire                    flush_i,

    // AXI4-Lite Read Address Channel
    output reg  [ADDR_WIDTH-1:0]   axi_araddr,
    output reg                     axi_arvalid,
    input  wire                    axi_arready,

    // AXI4-Lite Read Data Channel
    input  wire [DATA_WIDTH-1:0]   axi_rdata,
    input  wire [1:0]              axi_rresp,
    input  wire                    axi_rvalid,
    output wire                    axi_rready,


    output reg  [DATA_WIDTH-1:0]   instr_fetch_out,
    output reg  [ADDR_WIDTH-1:0]   pc_current_o,
    output reg                     fetch_valid,

    output wire                    stall_i,

    output reg                     instruction_access_fault
);

    //---------------------------------------------------------
    // FSM State Encoding
    //---------------------------------------------------------
    localparam [STATE_WIDTH-1:0] IDLE   = 2'b00;
    localparam [STATE_WIDTH-1:0] ADDR   = 2'b01;
    localparam [STATE_WIDTH-1:0] WAIT_R = 2'b10;

    reg flush_pending;

    reg [STATE_WIDTH-1:0] state;

    reg [ADDR_WIDTH-1:0] pc_latched;

    assign axi_rready = (state == WAIT_R);

    assign stall_i = (state != IDLE);

    //---------------------------------------------------------
    // Fetch Control FSM
    //---------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state         <= IDLE;
            axi_araddr    <= {ADDR_WIDTH{1'b0}};
            axi_arvalid   <= 1'b0;
            pc_latched    <= {ADDR_WIDTH{1'b0}};
            flush_pending <= 1'b0;
        end
        else begin
            case (state)

                //-------------------------------------------------
                // Initiate AXI Read Transaction
                //-------------------------------------------------
                IDLE: begin
                    axi_araddr    <= pc_current;
                    axi_arvalid   <= 1'b1;
                    pc_latched    <= pc_current;
                    state         <= ADDR;
                    flush_pending <= 1'b0;
                end

                //-------------------------------------------------
                // Wait for Address Handshake Completion
                //-------------------------------------------------
                ADDR: begin
                    if (flush_i)
                        flush_pending <= 1'b1;

                    if (axi_arvalid && axi_arready) begin
                        axi_arvalid <= 1'b0;
                        state       <= WAIT_R;
                    end
                end

                //-------------------------------------------------
                // Wait for Read Data
                //-------------------------------------------------
                WAIT_R: begin
                    if (flush_i)
                        flush_pending <= 1'b1;

                    if (axi_rvalid && axi_rready) begin
                        state         <= IDLE;
                        flush_pending <= 1'b0;
                    end
                end

                //-------------------------------------------------
                // Illegal / unreachable-by-design encoding recovery.
                // STATE_WIDTH=2 has 4 encodings but only 3 are used
                // (IDLE/ADDR/WAIT_R); without this branch a glitch,
                // reset race, or forced fault (2'b11) leaves `state`
                // permanently latched since no other logic ever
                // rewrites it -> FSM hangs forever (see A09).
                //-------------------------------------------------
                default: begin
                    state         <= IDLE;
                    axi_arvalid   <= 1'b0;
                    flush_pending <= 1'b0;
                end

            endcase
        end
    end

    //---------------------------------------------------------
    // Instruction Capture Logic
    //---------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            instr_fetch_out          <= {DATA_WIDTH{1'b0}};
            pc_current_o             <= {ADDR_WIDTH{1'b0}};
            fetch_valid              <= 1'b0;
            instruction_access_fault <= 1'b0;
        end
        else begin

            fetch_valid              <= 1'b0;
            instruction_access_fault <= 1'b0;

            if ((state == WAIT_R) &&
                axi_rvalid &&
                axi_rready) begin

                if (flush_i || flush_pending) begin
                    instr_fetch_out          <= {DATA_WIDTH{1'b0}};
                    pc_current_o             <= {ADDR_WIDTH{1'b0}};
                    fetch_valid              <= 1'b0;
                    instruction_access_fault <= 1'b0;
                end
                else begin
                    pc_current_o <= pc_latched;

                    // Successful AXI response
                    if (axi_rresp == 2'b00) begin
                        instr_fetch_out <= axi_rdata;
                        fetch_valid     <= 1'b1;
                    end
                    else begin
                        instr_fetch_out          <= {DATA_WIDTH{1'b0}};
                        pc_current_o             <= {ADDR_WIDTH{1'b0}};
                        instruction_access_fault <= 1'b1;
                    end
                end
            end
        end
    end

endmodule


