class c_1702649_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702649_6;
    c_1702649_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz1101zzz10xx0xzxz0z0100x1zz10xxzxzxzxxzxxxxzxxxzzzzxxzzzzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
