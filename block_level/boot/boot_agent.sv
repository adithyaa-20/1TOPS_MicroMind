
class boot_rom_agent extends uvm_agent;

    `uvm_component_utils(boot_rom_agent)

    boot_rom_sequencer sequencer;
    boot_rom_driver    driver;
    boot_rom_monitor   monitor;

    // Analysis port — exposes monitor's observed transactions upward to env
    uvm_analysis_port #(axi_seq_item_base) ap;

    function new(string name = "boot_rom_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        ap      = new("ap", this);
        monitor = boot_rom_monitor::type_id::create("monitor", this);

        if (get_is_active() == UVM_ACTIVE) begin
            sequencer = boot_rom_sequencer::type_id::create("sequencer", this);
            driver    = boot_rom_driver::type_id::create("driver", this);
            `uvm_info("AGENT", "ACTIVE mode — sequencer + driver + monitor created", UVM_LOW)
        end else begin
            `uvm_info("AGENT", "PASSIVE mode — monitor only", UVM_LOW)
        end
    endfunction

    
    function void connect_phase(uvm_phase phase);
        // Monitor → agent analysis port (upward)
        monitor.ap.connect(ap);

        // Driver ← sequencer (only in active mode)
        if (get_is_active() == UVM_ACTIVE)
            driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction

endclass : boot_rom_agent

