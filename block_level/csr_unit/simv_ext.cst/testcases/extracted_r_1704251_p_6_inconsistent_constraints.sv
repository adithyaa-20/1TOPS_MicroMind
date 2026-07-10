class c_1704251_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704251_6;
    c_1704251_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x0z011xx110z0100x10zx1x0zxz1zzxzxxzzxxxxxzzzxzzxzzxxxzxzxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
