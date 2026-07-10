class c_1703163_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703163_6;
    c_1703163_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11111xxxxz01010x00xzxx010xxx0z0xxxzxzzxxzxxxxxzxxzxxxxxzzzxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
