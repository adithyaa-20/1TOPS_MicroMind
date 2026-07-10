class c_1702407_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702407_6;
    c_1702407_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1010x11zxz0010xxx0zx0z1xxz11x1zzxxxzzzzzzzzxzzzzzzxxzzxzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
