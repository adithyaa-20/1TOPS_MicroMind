
class boot_rom_sequencer extends uvm_sequencer #(axi_seq_item_base);
    `uvm_component_utils(boot_rom_sequencer)

    function new(string name = "boot_rom_sequencer", uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass : boot_rom_sequencer

