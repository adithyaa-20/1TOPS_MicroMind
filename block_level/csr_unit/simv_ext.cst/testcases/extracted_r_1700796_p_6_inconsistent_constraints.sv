class c_1700796_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700796_6;
    c_1700796_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1z1z0z0xzzx0x0x101zxzzxx1101z0zzxxzzxxzzxxzzzxxxzzzxxzxzxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
