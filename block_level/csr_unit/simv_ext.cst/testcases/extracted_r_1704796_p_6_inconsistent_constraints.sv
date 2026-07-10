class c_1704796_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704796_6;
    c_1704796_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxx0zx101000xz1xzxx1xx1x001x10zzxxzzxzzzzxxzxzxxzxxxxxzzzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
