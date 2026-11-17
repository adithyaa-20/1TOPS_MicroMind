`ifndef MEMMAPDECODECHECKER_INCLUDED_
`define MEMMAPDECODECHECKER_INCLUDED_

class MemMapDecodeChecker extends uvm_component;
  `uvm_component_utils(MemMapDecodeChecker)

  virtual memmap_decode_if memmap_vif;

  function new(string name = "MemMapDecodeChecker",
               uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual memmap_decode_if)::get(
          this, "", "memmap_decode_vif", memmap_vif)) begin
      `uvm_fatal("MEMMAP_VIF", "memmap_decode_vif not found in config_db")
    end
  endfunction

  task run_phase(uvm_phase phase);
    logic [6:0] expected;
    logic [31:0] addr;

    forever begin
      @(posedge memmap_vif.clk);

      if (memmap_vif.rst_n !== 1'b1)
        continue;

      if ((memmap_vif.psel === 1'b1) &&
          (memmap_vif.penable === 1'b1) &&
          (memmap_vif.pready === 1'b1)) begin

        addr = memmap_vif.paddr;
        expected = 7'b0000000;

        if ((addr >= 32'h3000_0000) && (addr <= 32'h3000_0FFF))
          expected[0] = 1'b1; // UART
        else if ((addr >= 32'h3000_1000) && (addr <= 32'h3000_1FFF))
          expected[1] = 1'b1; // GPIO
        else if ((addr >= 32'h3000_2000) && (addr <= 32'h3000_2FFF))
          expected[2] = 1'b1; // SPI
        else if ((addr >= 32'h3000_3000) && (addr <= 32'h3000_3FFF))
          expected[3] = 1'b1; // I2C
        else if ((addr >= 32'h3000_4000) && (addr <= 32'h3000_4FFF))
          expected[4] = 1'b1; // TIMER
        else if ((addr >= 32'h3000_5000) && (addr <= 32'h3000_5FFF))
          expected[5] = 1'b1; // PLIC
        else if ((addr >= 32'h3001_0000) && (addr <= 32'h3001_BFFF))
          expected[6] = 1'b1; // CLINT

        if ((^addr === 1'bx) || (memmap_vif.selects !== expected)) begin
          `uvm_error("MEMMAP_DECODE",
            $sformatf("Decode mismatch: addr=0x%08h expected_selects=%07b actual_selects=%07b",
                      addr, expected, memmap_vif.selects))
        end
        else begin
          `uvm_info("MEMMAP_DECODE",
            $sformatf("PASS: addr=0x%08h selects=%07b",
                      addr, memmap_vif.selects), UVM_MEDIUM)
        end
      end
    end
  endtask

endclass

`endif
