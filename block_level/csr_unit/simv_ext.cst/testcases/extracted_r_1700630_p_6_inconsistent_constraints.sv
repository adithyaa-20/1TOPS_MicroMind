class c_1700630_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700630_6;
    c_1700630_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "010010x10xxxxxzz110x001x0x0x1x1xzxzxzzxxzxzzxzxxzxzxxzxzzxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
