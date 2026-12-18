`ifndef SUBSYSTEMMEMDECODESEQ_INCLUDED_
`define SUBSYSTEMMEMDECODESEQ_INCLUDED_

// 6.7: read base, middle and top word of every range, then probe unmapped addresses.
class SubsystemMemDecodeSeq extends SubsystemSocBaseSeq;
  `uvm_object_utils(SubsystemMemDecodeSeq)

  function new(string name = "SubsystemMemDecodeSeq");
    super.new(name);
  endfunction : new

  task hit(string n, bit [31:0] lo, bit [31:0] hi);
    bit [31:0] a[3], d, top;
    top  = (hi - 1) & 32'hFFFF_FFFC;          // works for inclusive or exclusive 'hi'
    a[0] = lo;
    a[1] = lo + (((top - lo) >> 1) & 32'hFFFF_FFFC);
    a[2] = top;
    foreach (a[i]) begin
      rd32(a[i], d);
      // base must be OKAY; a hole inside a peripheral may answer SLVERR but never DECERR
      result("TP-6.7-02", (i == 0) ? (last_rresp == 2'b00) : (last_rresp != 2'b11),
             $sformatf("%s read 0x%08h resp=%0d", n, a[i], last_rresp));
    end
  endtask : hit

  task gap(bit [31:0] a);
    bit [31:0] d;
    rd32(a, d);
    result("TP-6.7-04", last_rresp >= 2'b10, $sformatf("unmapped read 0x%08h resp=%0d", a, last_rresp));
    wr32(a, 32'hDEAD_BEEF);
    result("TP-6.7-04", last_bresp >= 2'b10, $sformatf("unmapped write 0x%08h resp=%0d", a, last_bresp));
  endtask : gap

  task body();
    import subsystem_addr_map_pkg::*;
    init_common();
    check_capture();
    if (!cap_ok) begin result("TP-6.7-02", 1'b0, "read-data capture not verified"); summary(); return; end

    hit("UART",  UART_R.lo,  UART_R.hi);
    hit("GPIO",  GPIO_R.lo,  GPIO_R.hi);
    hit("SPI",   SPI_R.lo,   SPI_R.hi);
    hit("I2C",   I2C_R.lo,   I2C_R.hi);
    hit("TIMER", TIMER_R.lo, TIMER_R.hi);
    hit("PLIC",  PLIC_R.lo,  PLIC_R.hi);
    hit("CLINT", CLINT_R.lo, CLINT_R.hi);

    gap(32'h2FFF_FFFC);                        // below the first peripheral
    gap(32'h3000_6000);
    gap(32'h3000_8000);
    gap(32'h3000_FFFC);
    gap(32'h3001_C000);                        // above CLINT
    summary();
  endtask : body

endclass : SubsystemMemDecodeSeq

`endif
