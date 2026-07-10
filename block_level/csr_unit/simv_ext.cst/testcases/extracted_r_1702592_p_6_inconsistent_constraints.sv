class c_1702592_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702592_6;
    c_1702592_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xz0100zxz11z1x1zzx1z1zz10z1z11zzzxxxzxxxzzxzxxzxxzzxxxxzxzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
