class axi_seq_item_base extends uvm_sequence_item;
    `uvm_object_utils(axi_seq_item_base)
    typedef enum logic {READ = 1'b0, WRITE = 1'b1} txn_type_e;
    rand txn_type_e txn_type;
    bit concurrent_rw;
    function new(string name = "axi_seq_item_base");
        super.new(name);
    endfunction
endclass : axi_seq_item_base
class axi_rd_seq_item extends axi_seq_item_base;
    `uvm_object_utils(axi_rd_seq_item)
    rand logic [31:0] araddr;
    rand logic [2:0]  arprot;
    rand int unsigned rready_delay;
    logic [31:0] rdata;
    logic [1:0]  rresp;
    int unsigned pipeline_depth;
    constraint txn_type_rd_c { txn_type == READ; }
    constraint word_align_c  { araddr[1:0] == 2'b00; }
    constraint in_range_c    { araddr[31:12] == 20'h0; }
    constraint rready_delay_c { rready_delay inside {[0:5]}; }
    constraint prot_c { arprot == 3'b000; }
    function new(string name = "axi_rd_seq_item");
        super.new(name);
    endfunction
    function string convert2string();
        return $sformatf("[READ]  araddr=0x%08h rready_delay=%0d | rdata=0x%08h rresp=2'b%02b",
                         araddr, rready_delay, rdata, rresp);
    endfunction
    function void do_copy(uvm_object rhs);
        axi_rd_seq_item rhs_;
        super.do_copy(rhs);
        if (!$cast(rhs_, rhs)) `uvm_fatal("RD_ITEM", "Cast failed")
        araddr       = rhs_.araddr;
        arprot       = rhs_.arprot;
        rready_delay = rhs_.rready_delay;
        rdata        = rhs_.rdata;
        rresp        = rhs_.rresp;
        pipeline_depth = rhs_.pipeline_depth;
    endfunction
endclass : axi_rd_seq_item
class axi_wr_seq_item extends axi_seq_item_base;
    `uvm_object_utils(axi_wr_seq_item)
    rand logic [31:0] awaddr;
    rand logic [2:0]  awprot;
    rand logic [31:0] wdata;
    rand logic [3:0]  wstrb;
    rand logic        aw_first;
    rand int unsigned bready_delay;
    logic [1:0] bresp;
    constraint txn_type_wr_c { txn_type == WRITE; }
    constraint word_align_c  { awaddr[1:0] == 2'b00; }
    constraint wstrb_c       { wstrb == 4'hF; }
    constraint aw_first_c    { aw_first dist {1'b1 := 40, 1'b0 := 40}; }
    constraint bready_delay_c { bready_delay inside {[0:15]}; }
    constraint prot_c { awprot == 3'b000; }
    function new(string name = "axi_wr_seq_item");
        super.new(name);
    endfunction
    function string convert2string();
        return $sformatf("[WRITE] awaddr=0x%08h wdata=0x%08h aw_first=%0b bready_delay=%0d | bresp=2'b%02b",
                         awaddr, wdata, aw_first, bready_delay, bresp);
    endfunction
    function void do_copy(uvm_object rhs);
        axi_wr_seq_item rhs_;
        super.do_copy(rhs);
        if (!$cast(rhs_, rhs)) `uvm_fatal("WR_ITEM", "Cast failed")
        awaddr       = rhs_.awaddr;
        awprot       = rhs_.awprot;
        wdata        = rhs_.wdata;
        wstrb        = rhs_.wstrb;
        aw_first     = rhs_.aw_first;
        bready_delay = rhs_.bready_delay;
        bresp        = rhs_.bresp;
    endfunction
endclass : axi_wr_seq_item
