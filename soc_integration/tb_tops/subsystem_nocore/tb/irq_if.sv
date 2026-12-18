`ifndef IRQ_IF_INCLUDED_
`define IRQ_IF_INCLUDED_

// Passive observation point for the interrupt side of the DUT (read by IrqMonitor):
//   irq / irq_id : PLIC output towards the core
//   intr_src     : the ten source lines into the PLIC (dut.i_periph.intr_src)
//   clint_*      : CLINT timer / software interrupt outputs (dut.i_periph)
interface irq_if (input logic clk);
  logic       rst_n;
  logic       irq;
  logic [3:0] irq_id;      // $clog2(N_SOURCE+1) with N_SOURCE = 10
  logic [9:0] intr_src;
  logic [1:0] clint_timer_irq;
  logic [1:0] clint_ipi;

  // ---- native-source evidence (6.5): which source lines really rose, and which of them
  //      were also reported by the PLIC (irq_id == n while intr_src[n] is high)
  logic [9:0] prev_src;
  bit   [9:0] seen_rise, seen_irq;
  initial begin prev_src = '0; seen_rise = '0; seen_irq = '0; end

  always @(posedge clk) begin
    if (rst_n === 1'b1) begin
      for (int k = 0; k < 10; k++)
        if (intr_src[k] === 1'b1 && prev_src[k] === 1'b0) seen_rise[k] <= 1'b1;
      if (irq === 1'b1 && irq_id < 4'd10 && intr_src[irq_id] === 1'b1) seen_irq[irq_id] <= 1'b1;
      prev_src <= intr_src;
    end
  end

  final $display("NATIVE_IRQ rise=%b irq_with_src=%b  (rightmost bit = source 0)", seen_rise, seen_irq);
  final begin
    if (seen_rise[9:1] !== 9'h1FF)
      $display("NATIVE_IRQ_FAIL: sources that never rose = %b (bit n = source n, sources 1 to 9 expected)", ~seen_rise[9:1]);
    else
      $display("NATIVE_IRQ_PASS: sources 1 to 9 all rose");
  end

  // ---- extra assertions / cover
  a_irq_known: assert property (@(posedge clk) disable iff (!rst_n)
                 !$isunknown({irq, irq_id, clint_timer_irq, clint_ipi}))
    else $error("SVA_IRQ_X: irq / irq_id / clint outputs are X after reset");

  genvar gi;
  generate
    for (gi = 1; gi < 10; gi++) begin : g_src
      c_src_rise: cover property (@(posedge clk) disable iff (!rst_n) $rose(intr_src[gi]));
      c_src_irq : cover property (@(posedge clk) disable iff (!rst_n)
                    irq && irq_id == 4'(gi) && intr_src[gi]);
    end
    for (gi = 0; gi < 2; gi++) begin : g_clint
      c_timer_rise: cover property (@(posedge clk) disable iff (!rst_n) $rose(clint_timer_irq[gi]));
      c_ipi_rise  : cover property (@(posedge clk) disable iff (!rst_n) $rose(clint_ipi[gi]));
    end
  endgenerate
endinterface : irq_if

`endif
