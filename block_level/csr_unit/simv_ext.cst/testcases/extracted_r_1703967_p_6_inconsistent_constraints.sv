class c_1703967_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703967_6;
    c_1703967_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0000x0x01x11101x001zzzzxx1zx1z1zzxzxxzxxzzxzzxxxzxxxxzzzxzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
