
interface boot_rom_if #(parameter ADDR_DECODE_CHECK = 0)
    (input logic clk, input logic rst_n);

    
    // Read Address Channel
    logic [31:0] araddr;
    logic [2:0]  arprot;
    logic        arvalid;
    logic        arready;

    // Read Data Channel
    logic [31:0] rdata;
    logic [1:0]  rresp;
    logic        rvalid;
    logic        rready;

    // Write Address Channel
    logic [31:0] awaddr;
    logic [2:0]  awprot;
    logic        awvalid;
    logic        awready;

    // Write Data Channel
    logic [31:0] wdata;
    logic [3:0]  wstrb;
    logic        wvalid;
    logic        wready;

    // Write Response Channel
    logic [1:0]  bresp;
    logic        bvalid;
    logic        bready;

    clocking master_cb @(posedge clk);
        default input #1 output #1;
        output araddr, arprot, arvalid;
        input  arready;
        input  rdata, rresp, rvalid;
        output rready;
        output awaddr, awprot, awvalid;
        input  awready;
        output wdata, wstrb, wvalid;
        input  wready;
        input  bresp, bvalid;
        output bready;
    endclocking

    clocking monitor_cb @(posedge clk);
        default input #1;
        input araddr, arprot, arvalid, arready;
        input rdata, rresp, rvalid, rready;
        input awaddr, awprot, awvalid, awready;
        input wdata, wstrb, wvalid, wready;
        input bresp, bvalid, bready;
    endclocking

    modport master_mp  (clocking master_cb,  input clk, rst_n);
    modport monitor_mp (clocking monitor_cb, input clk, rst_n);


    // A01 — ARREADY only when ARVALID=1 (AXI protocol rule)
    property p_arready_needs_arvalid;
        @(posedge clk) disable iff (!rst_n)
        arready |-> arvalid;
    endproperty
    A01_ARREADY_only_when_ARVALID:
        assert property (p_arready_needs_arvalid)
        else $error("[A01] ARREADY asserted without ARVALID");

    // A02 — ARREADY pulse width = 1 cycle
    property p_arready_pulse_1cy;
        @(posedge clk) disable iff (!rst_n)
        arready |=> !arready;
    endproperty
    A02_ARREADY_pulse_1cy:
        assert property (p_arready_pulse_1cy)
        else $error("[A02] ARREADY held high for more than 1 cycle");

    // A03 — RDATA/RRESP stable while RVALID=1 and RREADY=0
    property p_rdata_stable;
        @(posedge clk) disable iff (!rst_n)
        (rvalid && !rready) |=> $stable(rdata) && $stable(rresp);
    endproperty
    A03_RDATA_stable_until_RREADY:
        assert property (p_rdata_stable)
        else $error("[A03] RDATA/RRESP changed while RVALID=1 and RREADY=0");

    // A10 — BRESP always 2'b10 (SLVERR) at all times post-reset
    property p_bresp_always_slverr;
        @(posedge clk) disable iff (!rst_n)
        bresp == 2'b10;
    endproperty
    A10_BRESP_always_SLVERR:
        assert property (p_bresp_always_slverr)
        else $error("[A10] BRESP is not 2'b10 (SLVERR) — value=%0b", bresp);

    // A11 — BVALID held until BREADY sampled
    property p_bvalid_stable_until_bready;
        @(posedge clk) disable iff (!rst_n)
        $rose(bvalid) |-> bvalid throughout (bready [->1]);
    endproperty
    A11_BVALID_stable_until_BREADY:
        assert property (p_bvalid_stable_until_bready)
        else $error("[A11] BVALID deasserted before BREADY was sampled");

    // A17 — No X/Z on any AXI output after reset
    property p_no_x_z_on_outputs;
        @(posedge clk) disable iff (!rst_n)
        !$isunknown({arready, rdata, rresp, rvalid, awready, wready, bresp, bvalid});
    endproperty
    A17_no_X_Z_on_AXI_outputs:
        assert property (p_no_x_z_on_outputs)
        else $error("[A17] X or Z detected on AXI output signals");

endinterface : boot_rom_if

