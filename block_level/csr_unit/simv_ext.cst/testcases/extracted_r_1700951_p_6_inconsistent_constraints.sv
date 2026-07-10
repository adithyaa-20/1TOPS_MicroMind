class c_1700951_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700951_6;
    c_1700951_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zzzxx1z0xxxzx11zzx0zz1xx0x101xzzzzxzzzzzxxxzzxxzzxzzxxxzxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
