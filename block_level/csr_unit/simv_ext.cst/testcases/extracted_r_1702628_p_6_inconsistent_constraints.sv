class c_1702628_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702628_6;
    c_1702628_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0xzxzz0x1zxz01x1z11zz01x000xzxxxxzxxxxzxxzxzxxxxxzzxzzzxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
