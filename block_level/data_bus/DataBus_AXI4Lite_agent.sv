`ifndef DATABUS_AXI4LITE_AGENT_SV
`define DATABUS_AXI4LITE_AGENT_SV

class req_agent extends uvm_agent;

    `uvm_component_utils(req_agent)

    req_sequencer sqr;
    req_driver    drv;
    req_monitor   mon;

    uvm_active_passive_enum is_active = UVM_ACTIVE;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        mon = req_monitor::type_id::create("mon", this);
        if (is_active == UVM_ACTIVE) begin
            sqr = req_sequencer::type_id::create("sqr", this);
            drv = req_driver::type_id::create("drv", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if (is_active == UVM_ACTIVE)
            drv.seq_item_port.connect(sqr.seq_item_export);
    endfunction

endclass

//=============================================================
// axi_sd_agent : NOTE - the read (AR/R) and write (AW/W/B)
// channels of axi_sd_driver now pull from two INDEPENDENT
// sequencers (r_sqr / w_sqr) rather than a single shared one.
//
// Previously both drv.read_port and drv.write_port connected to
// the same sqr.seq_item_export. Since axi_sd_transaction items
// are generic (no read/write tag) and both forked driver tasks
// call get_next_item() concurrently, a single shared sequencer
// could hand a read-intended item to the write channel (or vice
// versa) depending on scheduling order alone - starving whichever
// channel lost the race, since the sequence only ever produces
// num_txns items total. Splitting into r_sqr/w_sqr removes the
// race structurally: each channel has its own dedicated FIFO and
// can never steal from the other.
//=============================================================
class axi_sd_agent extends uvm_agent;

    `uvm_component_utils(axi_sd_agent)

    axi_sd_sequencer r_sqr;   // dedicated to drv.read_port  (AR/R)
    axi_sd_sequencer w_sqr;   // dedicated to drv.write_port (AW/W/B)
    axi_sd_driver     drv;
    axi_monitor       mon;

    uvm_active_passive_enum is_active = UVM_ACTIVE;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        mon = axi_monitor::type_id::create("mon", this);
        if (is_active == UVM_ACTIVE) begin
            r_sqr = axi_sd_sequencer::type_id::create("r_sqr", this);
            w_sqr = axi_sd_sequencer::type_id::create("w_sqr", this);
            drv   = axi_sd_driver::type_id::create("drv", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if (is_active == UVM_ACTIVE) begin
            // read-channel process pulls only from r_sqr,
            // write-channel process pulls only from w_sqr
            drv.read_port.connect(r_sqr.seq_item_export);
            drv.write_port.connect(w_sqr.seq_item_export);
        end
    endfunction

endclass

`endif
