// ===================== ADDED SEQUENCES =====================

// Directed request sequence: ops are queued once by build_ops(), so the
// expected AXI read/write counts are known before the sequence starts.
class req_dir_seq extends req_base_seq;
    `uvm_object_utils(req_dir_seq)

    typedef struct { bit r; bit w; bit [2:0] f; bit [31:0] a; bit [31:0] d; } op_s;
    op_s q[$];
    bit  built;
    int unsigned n_sent;

    function new(string name = "req_dir_seq");
        super.new(name);
    endfunction

    virtual function void build_ops();
    endfunction

    function void add(bit r, bit w, bit [2:0] f, bit [31:0] a, bit [31:0] d = 32'h0);
        op_s o;
        o.r = r; o.w = w; o.f = f; o.a = a; o.d = d;
        q.push_back(o);
    endfunction

    function void ensure_built();
        if (!built) begin build_ops(); built = 1; end
    endfunction

    function bit is_misaligned(bit [2:0] f, bit [31:0] a);
        return (f[1] && (a[1:0] != 2'b00)) || ((f[1:0] == 2'b01) && a[0]);
    endfunction

    // AXI transactions this sequence will cause (misaligned never reaches the bus)
    function void counts(output int unsigned nr, output int unsigned nw);
        ensure_built();
        nr = 0; nw = 0;
        foreach (q[i]) begin
            if (is_misaligned(q[i].f, q[i].a)) continue;
            if (q[i].r)      nr++;
            else if (q[i].w) nw++;
        end
    endfunction

    task body();
        req_transaction req;
        ensure_built();
        foreach (q[i]) begin
            req = req_transaction::type_id::create("req");
            start_item(req);
            req.mem_r      = q[i].r;
            req.mem_wr     = q[i].w;
            req.funct3     = q[i].f;
            req.alu_result = q[i].a;
            req.rd2        = q[i].d;
            finish_item(req);
            n_sent++;
        end
    endtask

    task post_body();
        `uvm_info("SEQ_CNT", $sformatf("%s: %0d items", get_type_name(), n_sent), UVM_LOW)
    endtask
endclass

// 1. every ordered pair of 8 operation types back to back (64 pairs, 128 items)
class op_pair_matrix_seq extends req_dir_seq;
    `uvm_object_utils(op_pair_matrix_seq)
    function new(string name = "op_pair_matrix_seq"); super.new(name); endfunction
    function void add_op(int k, int salt);
        bit [31:0] off = salt * 32'h10;
        case (k)
            0: add(1, 0, 3'b000, 32'h0000_1001 + off, $urandom);  // LB
            1: add(1, 0, 3'b101, 32'h0000_2002 + off, $urandom);  // LHU
            2: add(1, 0, 3'b010, 32'h0000_3000 + off, $urandom);  // LW
            3: add(0, 1, 3'b000, 32'h0000_4003 + off, $urandom);  // SB
            4: add(0, 1, 3'b001, 32'h0000_5002 + off, $urandom);  // SH
            5: add(0, 1, 3'b010, 32'h0000_6000 + off, $urandom);  // SW
            6: add(1, 0, 3'b010, 32'h0000_7001 + off, $urandom);  // misaligned LW
            default: add(0, 1, 3'b010, 32'h0000_8002 + off, $urandom); // misaligned SW
        endcase
    endfunction
    function void build_ops();
        for (int a = 0; a < 8; a++)
            for (int b = 0; b < 8; b++) begin
                add_op(a, a*8 + b);
                add_op(b, a*8 + b);
            end
    endfunction
endclass

// 2. reserved funct3 encodings 011/110/111, aligned and misaligned (12 items)
class reserved_funct3_seq extends req_dir_seq;
    `uvm_object_utils(reserved_funct3_seq)
    function new(string name = "reserved_funct3_seq"); super.new(name); endfunction
    function void build_ops();
        bit [2:0] fs[3] = '{3'b011, 3'b110, 3'b111};
        foreach (fs[i]) begin
            add(1, 0, fs[i], 32'h100, $urandom);
            add(0, 1, fs[i], 32'h104, $urandom);
            add(1, 0, fs[i], 32'h201, $urandom);
            add(0, 1, fs[i], 32'h202, $urandom);
        end
    endfunction
endclass

// 3. walking-1 / walking-0 on aligned addresses, word load and store (120 items)
class addr_walking_seq extends req_dir_seq;
    `uvm_object_utils(addr_walking_seq)
    function new(string name = "addr_walking_seq"); super.new(name); endfunction
    function void build_ops();
        for (int i = 2; i < 32; i++) begin
            bit [31:0] one = 32'h1 << i;
            add(1, 0, 3'b010, one, $urandom);
            add(0, 1, 3'b010, one, $urandom);
            add(1, 0, 3'b010, ~one & 32'hFFFF_FFFC, $urandom);
            add(0, 1, 3'b010, ~one & 32'hFFFF_FFFC, $urandom);
        end
    endfunction
endclass

// 4. data patterns on rd2 for SB (4 offsets), SH (2), SW (1): 7 x 66 = 462 stores
class store_data_pattern_seq extends req_dir_seq;
    `uvm_object_utils(store_data_pattern_seq)
    function new(string name = "store_data_pattern_seq"); super.new(name); endfunction
    function void add_pats(bit [2:0] f, bit [31:0] a);
        for (int i = 0; i < 32; i++) begin
            add(0, 1, f, a, 32'h1 << i);
            add(0, 1, f, a, ~(32'h1 << i));
        end
        add(0, 1, f, a, 32'hAAAA_AAAA);
        add(0, 1, f, a, 32'h5555_5555);
    endfunction
    function void build_ops();
        for (int off = 0; off < 4; off++) add_pats(3'b000, 32'h100 + off);
        for (int off = 0; off < 4; off += 2) add_pats(3'b001, 32'h100 + off);
        add_pats(3'b010, 32'h100);
    endfunction
endclass

// 5. SLVERR/DECERR on every load and store kind (cycled by the BFM), 80 items
class error_all_sizes_seq extends req_dir_seq;
    `uvm_object_utils(error_all_sizes_seq)
    function new(string name = "error_all_sizes_seq"); super.new(name); endfunction
    function void build_ops();
        for (int p = 0; p < 4; p++) begin
            for (int off = 0; off < 4; off++) begin
                add(1, 0, 3'b000, 32'h400 + off, 0);
                add(1, 0, 3'b100, 32'h400 + off, 0);
            end
            for (int off = 0; off < 4; off += 2) begin
                add(1, 0, 3'b001, 32'h400 + off, 0);
                add(1, 0, 3'b101, 32'h400 + off, 0);
            end
            add(1, 0, 3'b010, 32'h400, 0);
            for (int off = 0; off < 4; off++) add(0, 1, 3'b000, 32'h500 + off, $urandom);
            for (int off = 0; off < 4; off += 2) add(0, 1, 3'b001, 32'h500 + off, $urandom);
            add(0, 1, 3'b010, 32'h500, $urandom);
        end
    endfunction
endclass

// 6. 16 loads + 16 stores of mixed size (32 items); the BFM cycles 8 delay profiles
class latency_extremes_seq extends req_dir_seq;
    `uvm_object_utils(latency_extremes_seq)
    function new(string name = "latency_extremes_seq"); super.new(name); endfunction
    function void build_ops();
        for (int i = 0; i < 16; i++) begin
            case (i % 3)
                0: begin add(1, 0, 3'b010, 32'h100 + 4*i, 0); add(0, 1, 3'b010, 32'h200 + 4*i, $urandom); end
                1: begin add(1, 0, 3'b000, 32'h101 + 4*i, 0); add(0, 1, 3'b000, 32'h201 + 4*i, $urandom); end
                default: begin add(1, 0, 3'b101, 32'h102 + 4*i, 0); add(0, 1, 3'b001, 32'h202 + 4*i, $urandom); end
            endcase
        end
    endfunction
endclass

// 7. all 5 load funct3 x every legal byte offset, 8 passes (104 items)
class load_extract_matrix_seq extends req_dir_seq;
    `uvm_object_utils(load_extract_matrix_seq)
    function new(string name = "load_extract_matrix_seq"); super.new(name); endfunction
    function void build_ops();
        for (int p = 0; p < 8; p++) begin
            for (int off = 0; off < 4; off++) begin
                add(1, 0, 3'b000, 32'h300 + off, 0);
                add(1, 0, 3'b100, 32'h300 + off, 0);
            end
            for (int off = 0; off < 4; off += 2) begin
                add(1, 0, 3'b001, 32'h300 + off, 0);
                add(1, 0, 3'b101, 32'h300 + off, 0);
            end
            add(1, 0, 3'b010, 32'h300, 0);
        end
    endfunction
endclass

// 8. 32 idle cycles (mem_r = mem_wr = 0, random funct3/addr/data), then a load and a store
class idle_quiet_seq extends req_dir_seq;
    `uvm_object_utils(idle_quiet_seq)
    function new(string name = "idle_quiet_seq"); super.new(name); endfunction
    function void build_ops();
        repeat (32) add(0, 0, $urandom, $urandom, $urandom);
        add(1, 0, 3'b010, 32'h100, 0);
        add(0, 1, 3'b010, 32'h104, $urandom);
    endfunction
endclass

// 9. 400 random items (45% load, 45% store, 10% idle), 70% aligned
class error_stress_seq extends req_dir_seq;
    `uvm_object_utils(error_stress_seq)
    function new(string name = "error_stress_seq"); super.new(name); endfunction
    function void build_ops();
        bit [2:0] fv[5] = '{3'b000, 3'b001, 3'b010, 3'b100, 3'b101};
        for (int i = 0; i < 400; i++) begin
            int        k = $urandom_range(0, 99);
            bit [2:0]  f = fv[$urandom_range(0, 4)];
            bit [31:0] a = $urandom;
            if ($urandom_range(0, 9) < 7) begin
                if (f[1:0] == 2'b01) a[0] = 1'b0;
                else if (f[1])       a[1:0] = 2'b00;
            end
            if (k < 45)      add(1, 0, f, a, 0);
            else if (k < 90) add(0, 1, f, a, $urandom);
            else             add(0, 0, f, a, $urandom);
        end
    endfunction
endclass

// single operation, fields set by the test (used by the reset-in-state tests)
class single_op_seq extends req_dir_seq;
    `uvm_object_utils(single_op_seq)
    bit        op_r, op_w;
    bit [2:0]  op_f;
    bit [31:0] op_a;
    function new(string name = "single_op_seq"); super.new(name); endfunction
    function void build_ops();
        add(op_r, op_w, op_f, op_a, 32'hDEAD_BEEF);
    endfunction
endclass

// AXI subordinate stream with controlled response and delay profile.
//  rmode: 0 all OKAY | 1 cycle SLVERR,OKAY,DECERR,OKAY | 2 random, err_pct % errors
//  dmode: 0 zero delay | 1 cycle 8 fixed profiles | 2 random 0..max_d on every channel
//  fixed_r / fixed_b >= 0 force r_valid_delay / b_valid_delay (parks the DUT in READ_DATA / WRITE_RESP)
class axi_ext_seq extends axi_base_seq;
    `uvm_object_utils(axi_ext_seq)
    int unsigned num_txns = 0;
    int rmode = 0, err_pct = 0, dmode = 0, max_d = 0;
    int fixed_r = -1, fixed_b = -1;

    function new(string name = "axi_ext_seq"); super.new(name); endfunction

    task body();
        axi_sd_transaction cfg;
        bit [1:0] rr;
        int d_ar, d_r, d_aw, d_w, d_b;
        for (int i = 0; i < num_txns; i++) begin
            if (rmode == 1) begin
                case (i % 4)
                    0:       rr = AXI_SLVERR_C;
                    2:       rr = AXI_DECERR_C;
                    default: rr = AXI_OKAY_C;
                endcase
            end
            else if (rmode == 2) begin
                if ($urandom_range(0, 99) < err_pct) rr = $urandom_range(0, 1) ? AXI_SLVERR_C : AXI_DECERR_C;
                else                                  rr = AXI_OKAY_C;
            end
            else rr = AXI_OKAY_C;

            d_ar = 0; d_r = 0; d_aw = 0; d_w = 0; d_b = 0;
            if (dmode == 1) begin
                case (i % 8)
                    1: begin d_ar = 1;  d_r = 1;  d_aw = 1;  d_w = 1;  d_b = 1;  end
                    2: begin d_ar = 10; d_r = 10; d_aw = 10; d_w = 10; d_b = 10; end
                    3: begin d_ar = 50; d_r = 50; d_aw = 50; d_w = 50; d_b = 50; end
                    4: begin d_w = 30; end
                    5: begin d_aw = 30; end
                    6: begin d_ar = 30; d_r = 30; d_aw = 30; d_w = 30; d_b = 30; end
                    7: begin d_r = 30; d_b = 30; end
                    default: ;
                endcase
            end
            else if (dmode == 2) begin
                d_ar = $urandom_range(0, max_d); d_r = $urandom_range(0, max_d);
                d_aw = $urandom_range(0, max_d); d_w = $urandom_range(0, max_d);
                d_b  = $urandom_range(0, max_d);
            end
            if (fixed_r >= 0) d_r = fixed_r;
            if (fixed_b >= 0) d_b = fixed_b;

            cfg = axi_sd_transaction::type_id::create("cfg");
            cfg.c_delays.constraint_mode(0);
            cfg.c_resp.constraint_mode(0);
            start_item(cfg);
            assert(cfg.randomize() with {
                ar_ready_delay == d_ar; r_valid_delay == d_r;
                aw_ready_delay == d_aw; w_ready_delay == d_w; b_valid_delay == d_b;
                rresp == rr; bresp == rr;
                never_ar_ready == 0; never_w_ready == 0;
            });
            finish_item(cfg);
        end
    endtask
endclass
