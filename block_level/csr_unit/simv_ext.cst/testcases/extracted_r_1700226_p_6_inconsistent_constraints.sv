class c_1700226_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700226_6;
    c_1700226_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10x1101000x10zz0xzzz1zxzx1z0z0xxzxxzxxxzzxzzzzxzxzzxxxxxzxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
