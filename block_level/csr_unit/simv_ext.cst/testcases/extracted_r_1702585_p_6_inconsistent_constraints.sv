class c_1702585_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702585_6;
    c_1702585_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1xxx0x01x110zx1z0x0zxzz1z11zzzxzxzxxzzzxxzxxzzxzxxxzxzxzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
