class c_1704300_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704300_6;
    c_1704300_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xz0x010x10xx01xx10x0010x001z11zzzxzxzxxxzzzzzxxzzzxzzxzzzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
