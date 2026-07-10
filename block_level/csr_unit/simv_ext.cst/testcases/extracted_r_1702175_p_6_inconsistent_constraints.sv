class c_1702175_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702175_6;
    c_1702175_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111zxxzxzzxzz0zxz1x01x0z10z1x1z1zzxxzxzzzxxzzzxzxzxzzzzxxxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
