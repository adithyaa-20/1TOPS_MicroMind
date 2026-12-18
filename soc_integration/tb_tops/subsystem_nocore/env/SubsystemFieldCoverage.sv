`ifndef SUBSYSTEMFIELDCOVERAGE_INCLUDED_
`define SUBSYSTEMFIELDCOVERAGE_INCLUDED_

`uvm_analysis_imp_decl(_fcv_wr)
`uvm_analysis_imp_decl(_fcv_rd)

class SubsystemFieldCoverage extends uvm_component;
  `uvm_component_utils(SubsystemFieldCoverage)

  uvm_analysis_imp_fcv_wr #(Axi4LiteMasterWriteTransaction, SubsystemFieldCoverage) wrImp;
  uvm_analysis_imp_fcv_rd #(Axi4LiteMasterReadTransaction,  SubsystemFieldCoverage) rdImp;

  // bus observer state (used by the register sequences to get responses and read data)
  static SubsystemFieldCoverage inst;
  static int unsigned wr_cnt, rd_cnt, timeouts;
  static bit [1:0]  last_bresp, last_rresp;
  static bit [31:0] last_rdata;

  bit dlab_q;
  // sampled fields
  bit [1:0] u_wl; bit u_stop, u_pen, u_even, u_force, u_brk, u_dlab;
  bit [3:0] u_ier;
  bit u_lb, u_rts, u_dtr, u_out1, u_out2;
  bit [1:0] u_tl; bit u_fen, u_frx, u_ftx;
  bit [1:0] g_mode; bit g_mreg; bit [1:0] g_cfg; bit [31:0] g_en;
  bit [2:0] g_ie_idx; bit g_ie_nz; bit [2:0] g_w1c_idx; bit [1:0] g_op_idx; bit g_op_nz;
  bit t_id, t_en; bit [2:0] t_pre; bit t_cid, t_cmp_nz;
  bit i_en, i_ien; bit [15:0] i_pre; bit [3:0] i_cmd4;
  bit s_en, s_cnt; bit [7:0] s_div; bit [5:0] s_cl, s_al; bit [15:0] s_dl;
  bit [3:0] p_src; bit [2:0] p_prio, p_thr; bit [3:0] p_ie_bit, p_le_bit;
  bit c_core, c_msip, c_mt_hi; bit [1:0] c_cmp_idx, c_cmp_kind;

  // ---------------- UART ----------------
  covergroup uart_lcr_cg;
    option.per_instance = 1;
    cp_wl: coverpoint u_wl;  cp_stop: coverpoint u_stop;  cp_pen: coverpoint u_pen;
    cp_even: coverpoint u_even;  cp_force: coverpoint u_force;  cp_brk: coverpoint u_brk;
    cp_dlab: coverpoint u_dlab;
    cx_frame:  cross cp_wl, cp_pen, cp_stop;
    cx_parity: cross cp_pen, cp_even, cp_force;
  endgroup
  covergroup uart_ier_cg;
    option.per_instance = 1;
    cp_rda: coverpoint u_ier[0];  cp_thre: coverpoint u_ier[1];
    cp_rls: coverpoint u_ier[2];  cp_ms:   coverpoint u_ier[3];
  endgroup
  covergroup uart_mcr_cg;
    option.per_instance = 1;
    cp_lb: coverpoint u_lb;  cp_rts: coverpoint u_rts;  cp_dtr: coverpoint u_dtr;
    cp_o1: coverpoint u_out1;  cp_o2: coverpoint u_out2;
    cx_lb: cross cp_lb, cp_rts, cp_dtr;
  endgroup
  covergroup uart_fcr_cg;
    option.per_instance = 1;
    cp_tl: coverpoint u_tl;  cp_en: coverpoint u_fen;  cp_rx: coverpoint u_frx;  cp_tx: coverpoint u_ftx;
    cx_tl: cross cp_tl, cp_en;
  endgroup
  // ---------------- GPIO ----------------
  covergroup gpio_mode_cg;
    option.per_instance = 1;
    cp_mode: coverpoint g_mode;  cp_reg: coverpoint g_mreg;
    cx_mode: cross cp_mode, cp_reg;
  endgroup
  covergroup gpio_cfg_cg;
    option.per_instance = 1;
    cp_cfg: coverpoint g_cfg;
  endgroup
  covergroup gpio_en_cg;
    option.per_instance = 1;
    cp_en: coverpoint g_en { bins zero = {0}; bins ones = {32'hFFFF_FFFF}; bins mixed = {[1:32'hFFFF_FFFE]}; }
  endgroup
  covergroup gpio_ie_cg;
    option.per_instance = 1;
    cp_idx: coverpoint g_ie_idx { bins b[] = {[0:3]}; }  cp_nz: coverpoint g_ie_nz;
    cx_ie: cross cp_idx, cp_nz;
  endgroup
  covergroup gpio_w1c_cg;
    option.per_instance = 1;
    cp_idx: coverpoint g_w1c_idx { bins b[] = {[0:4]}; }
  endgroup
  covergroup gpio_op_cg;
    option.per_instance = 1;
    cp_idx: coverpoint g_op_idx;  cp_nz: coverpoint g_op_nz;
    cx_op: cross cp_idx, cp_nz;
  endgroup
  // ---------------- Timer ----------------
  covergroup timer_ctrl_cg;
    option.per_instance = 1;
    cp_id: coverpoint t_id;  cp_en: coverpoint t_en;  cp_pre: coverpoint t_pre;
    cx_t: cross cp_id, cp_en, cp_pre;
  endgroup
  covergroup timer_cmp_cg;
    option.per_instance = 1;
    cp_id: coverpoint t_cid;  cp_nz: coverpoint t_cmp_nz;
    cx_c: cross cp_id, cp_nz;
  endgroup
  // ---------------- I2C ----------------
  covergroup i2c_ctrl_cg;
    option.per_instance = 1;
    cp_en: coverpoint i_en;  cp_ien: coverpoint i_ien;
    cx_i: cross cp_en, cp_ien;
  endgroup
  covergroup i2c_pre_cg;
    option.per_instance = 1;
    cp_pre: coverpoint i_pre { bins zero = {0}; bins low = {[1:255]}; bins high = {[256:65534]}; bins max = {65535}; }
  endgroup
  covergroup i2c_cmd_cg;
    option.per_instance = 1;
    cp_sta: coverpoint i_cmd4[3];  cp_sto: coverpoint i_cmd4[2];
    cp_rd:  coverpoint i_cmd4[1];  cp_wr:  coverpoint i_cmd4[0];
  endgroup
  // ---------------- SPI ----------------
  covergroup spi_int_cg;
    option.per_instance = 1;
    cp_en: coverpoint s_en;  cp_cnt: coverpoint s_cnt;
    cx_s: cross cp_en, cp_cnt;
  endgroup
  covergroup spi_div_cg;
    option.per_instance = 1;
    cp_div: coverpoint s_div { bins zero = {0}; bins one = {1}; bins low = {[2:15]}; bins mid = {[16:254]}; bins max = {255}; }
  endgroup
  covergroup spi_len_cg;
    option.per_instance = 1;
    cp_cl: coverpoint s_cl { bins zero = {0}; bins mid = {[1:31]}; bins big = {[32:63]}; }
    cp_al: coverpoint s_al { bins zero = {0}; bins mid = {[1:31]}; bins big = {[32:63]}; }
    cp_dl: coverpoint s_dl { bins zero = {0}; bins lo = {[1:255]}; bins big = {[256:65535]}; }
  endgroup
  // ---------------- PLIC ----------------
  covergroup plic_prio_cg;
    option.per_instance = 1;
    cp_src: coverpoint p_src { bins s[] = {[0:9]}; }  cp_prio: coverpoint p_prio;
    cx_p: cross cp_src, cp_prio;
  endgroup
  covergroup plic_thr_cg;
    option.per_instance = 1;
    cp_thr: coverpoint p_thr;
  endgroup
  covergroup plic_ie_cg;
    option.per_instance = 1;
    cp_bit: coverpoint p_ie_bit { bins b[] = {[0:9]}; }
  endgroup
  covergroup plic_le_cg;
    option.per_instance = 1;
    cp_bit: coverpoint p_le_bit { bins b[] = {[0:9]}; }
  endgroup
  // ---------------- CLINT ----------------
  covergroup clint_msip_cg;
    option.per_instance = 1;
    cp_core: coverpoint c_core;  cp_val: coverpoint c_msip;
    cx_m: cross cp_core, cp_val;
  endgroup
  covergroup clint_cmp_cg;
    option.per_instance = 1;
    cp_idx: coverpoint c_cmp_idx;
    cp_kind: coverpoint c_cmp_kind { bins zero = {0}; bins nz = {1}; bins ones = {2}; }
    cx_c: cross cp_idx, cp_kind;
  endgroup
  covergroup clint_mtime_cg;
    option.per_instance = 1;
    cp_hi: coverpoint c_mt_hi;
  endgroup

  function new(string name = "SubsystemFieldCoverage", uvm_component parent = null);
    super.new(name, parent);
    uart_lcr_cg = new();  uart_ier_cg = new();  uart_mcr_cg = new();  uart_fcr_cg = new();
    gpio_mode_cg = new(); gpio_cfg_cg = new();  gpio_en_cg = new();   gpio_ie_cg = new();
    gpio_w1c_cg = new();  gpio_op_cg = new();
    timer_ctrl_cg = new(); timer_cmp_cg = new();
    i2c_ctrl_cg = new();  i2c_pre_cg = new();   i2c_cmd_cg = new();
    spi_int_cg = new();   spi_div_cg = new();   spi_len_cg = new();
    plic_prio_cg = new(); plic_thr_cg = new();  plic_ie_cg = new();   plic_le_cg = new();
    clint_msip_cg = new(); clint_cmp_cg = new(); clint_mtime_cg = new();
    inst = this;
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    wrImp = new("wrImp", this);
    rdImp = new("rdImp", this);
  endfunction

  // ---- bus observer ----
  function void write_fcv_wr(Axi4LiteMasterWriteTransaction t);
    last_bresp = t.bresp;
    wr_cnt++;
  endfunction
  function void write_fcv_rd(Axi4LiteMasterReadTransaction t);
    last_rdata = t.rdata;
    last_rresp = t.rresp;
    rd_cnt++;
  endfunction
  static task wait_wr(int unsigned c0);
    int unsigned n = 0;
    while (wr_cnt == c0 && n < 2000) begin #10ns; n++; end
    if (wr_cnt == c0) timeouts++;
  endtask
  static task wait_rd(int unsigned c0);
    int unsigned n = 0;
    while (rd_cnt == c0 && n < 2000) begin #10ns; n++; end
    if (rd_cnt == c0) timeouts++;
  endtask

  // ---- field sampling (called for every write) ----
  static function void sample_wr(bit [31:0] a, bit [31:0] d);
    if (inst != null) inst.sample_write(a, d);
  endfunction

  function void sample_write(bit [31:0] a, bit [31:0] d);
    bit [31:0] o;
    o = a & 32'h0000_0FFF;
    case (a[31:12])
      20'h30000: samp_uart(o, d);
      20'h30001: samp_gpio(o, d);
      20'h30002: samp_spi(o, d);
      20'h30003: samp_i2c(o, d);
      20'h30004: samp_timer(o, d);
      20'h30005: samp_plic(o, d);
      default: if (a[31:16] == 16'h3001) samp_clint(a[15:0], d);
    endcase
  endfunction

  function void samp_uart(bit [31:0] o, bit [31:0] d);
    if (o[11:5] != 0) return;
    case (o[4:2])
      3'b011: begin
        u_wl = d[1:0]; u_stop = d[2]; u_pen = d[3]; u_even = d[4];
        u_force = d[5]; u_brk = d[6]; u_dlab = d[7];
        uart_lcr_cg.sample();
        dlab_q = d[7];
      end
      3'b001: if (!dlab_q) begin u_ier = d[3:0]; uart_ier_cg.sample(); end
      3'b100: begin
        u_lb = d[4]; u_out2 = d[3]; u_out1 = d[2]; u_rts = d[1]; u_dtr = d[0];
        uart_mcr_cg.sample();
      end
      3'b010: begin
        u_tl = d[7:6]; u_ftx = d[2]; u_frx = d[1]; u_fen = d[0];
        uart_fcr_cg.sample();
      end
      default: ;
    endcase
  endfunction

  function void samp_gpio(bit [31:0] o, bit [31:0] d);
    case (o)
      32'h004: begin g_cfg = d[1:0]; gpio_cfg_cg.sample(); end
      32'h008, 32'h00C: begin
        for (int k = 0; k < 16; k++) begin
          g_mode = d[2*k +: 2]; g_mreg = (o == 32'h00C); gpio_mode_cg.sample();
        end
      end
      32'h080: begin g_en = d; gpio_en_cg.sample(); end
      32'h380, 32'h400, 32'h480, 32'h500: begin
        g_ie_idx = (o - 32'h380) >> 7; g_ie_nz = (d != 0); gpio_ie_cg.sample();
      end
      32'h580, 32'h600, 32'h680, 32'h700, 32'h780: begin
        g_w1c_idx = (o - 32'h580) >> 7; gpio_w1c_cg.sample();
      end
      32'h200, 32'h280, 32'h300, 32'h180: begin
        g_op_idx = (o == 32'h200) ? 2'd0 : (o == 32'h280) ? 2'd1 : (o == 32'h300) ? 2'd2 : 2'd3;
        g_op_nz = (d != 0); gpio_op_cg.sample();
      end
      default: ;
    endcase
  endfunction

  function void samp_timer(bit [31:0] o, bit [31:0] d);
    if (o[11:5] != 0) return;
    case (o[3:2])
      2'd1: begin t_id = o[4]; t_en = d[0]; t_pre = d[5:3]; timer_ctrl_cg.sample(); end
      2'd2: begin t_cid = o[4]; t_cmp_nz = (d != 0); timer_cmp_cg.sample(); end
      default: ;
    endcase
  endfunction

  function void samp_i2c(bit [31:0] o, bit [31:0] d);
    if (o[11:6] != 0) return;
    case (o[5:2])
      4'd0: begin i_pre = d[15:0]; i2c_pre_cg.sample(); end
      4'd1: begin i_en = d[7]; i_ien = d[6]; i2c_ctrl_cg.sample(); end
      4'd5: begin i_cmd4 = d[7:4]; i2c_cmd_cg.sample(); end
      default: ;
    endcase
  endfunction

  function void samp_spi(bit [31:0] o, bit [31:0] d);
    if (o[11:6] != 0) return;
    case (o[5:2])
      4'd1: begin s_div = d[7:0]; spi_div_cg.sample(); end
      4'd4: begin s_cl = d[5:0]; s_al = d[13:8]; s_dl = d[31:16]; spi_len_cg.sample(); end
      4'd9: begin s_en = d[31]; s_cnt = d[30]; spi_int_cg.sample(); end
      default: ;
    endcase
  endfunction

  function void samp_plic(bit [31:0] o, bit [31:0] d);
    if (o >= 32'h008 && o <= 32'h02C && o[1:0] == 0) begin
      p_src = (o - 32'h008) >> 2; p_prio = d[2:0]; plic_prio_cg.sample();
    end else if (o == 32'h004) begin
      for (int k = 0; k < 10; k++) if (d[k]) begin p_le_bit = k; plic_le_cg.sample(); end
    end else if (o == 32'h030) begin
      for (int k = 0; k < 10; k++) if (d[k]) begin p_ie_bit = k; plic_ie_cg.sample(); end
    end else if (o == 32'h034) begin
      p_thr = d[2:0]; plic_thr_cg.sample();
    end
  endfunction

  function void samp_clint(bit [15:0] o, bit [31:0] d);
    if (o == 16'h0000 || o == 16'h0004) begin
      c_core = o[2]; c_msip = d[0]; clint_msip_cg.sample();
    end else if (o >= 16'h4000 && o <= 16'h400C) begin
      c_cmp_idx = (o - 16'h4000) >> 2;
      c_cmp_kind = (d == 0) ? 2'd0 : (d == 32'hFFFF_FFFF) ? 2'd2 : 2'd1;
      clint_cmp_cg.sample();
    end else if (o == 16'hBFF8 || o == 16'hBFFC) begin
      c_mt_hi = (o == 16'hBFFC); clint_mtime_cg.sample();
    end
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("FIELD_COV", $sformatf("UART lcr=%0.1f ier=%0.1f mcr=%0.1f fcr=%0.1f",
      uart_lcr_cg.get_coverage(), uart_ier_cg.get_coverage(), uart_mcr_cg.get_coverage(), uart_fcr_cg.get_coverage()), UVM_LOW)
    `uvm_info("FIELD_COV", $sformatf("GPIO mode=%0.1f cfg=%0.1f en=%0.1f ie=%0.1f w1c=%0.1f op=%0.1f",
      gpio_mode_cg.get_coverage(), gpio_cfg_cg.get_coverage(), gpio_en_cg.get_coverage(),
      gpio_ie_cg.get_coverage(), gpio_w1c_cg.get_coverage(), gpio_op_cg.get_coverage()), UVM_LOW)
    `uvm_info("FIELD_COV", $sformatf("TIMER ctrl=%0.1f cmp=%0.1f  I2C ctrl=%0.1f pre=%0.1f cmd=%0.1f  SPI int=%0.1f div=%0.1f len=%0.1f",
      timer_ctrl_cg.get_coverage(), timer_cmp_cg.get_coverage(), i2c_ctrl_cg.get_coverage(),
      i2c_pre_cg.get_coverage(), i2c_cmd_cg.get_coverage(), spi_int_cg.get_coverage(),
      spi_div_cg.get_coverage(), spi_len_cg.get_coverage()), UVM_LOW)
    `uvm_info("FIELD_COV", $sformatf("PLIC prio=%0.1f thr=%0.1f ie=%0.1f le=%0.1f  CLINT msip=%0.1f cmp=%0.1f mtime=%0.1f  bus_timeouts=%0d",
      plic_prio_cg.get_coverage(), plic_thr_cg.get_coverage(), plic_ie_cg.get_coverage(), plic_le_cg.get_coverage(),
      clint_msip_cg.get_coverage(), clint_cmp_cg.get_coverage(), clint_mtime_cg.get_coverage(), timeouts), UVM_LOW)
  endfunction
endclass : SubsystemFieldCoverage

`endif
