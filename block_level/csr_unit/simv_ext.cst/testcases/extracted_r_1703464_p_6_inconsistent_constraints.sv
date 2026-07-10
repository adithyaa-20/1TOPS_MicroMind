class c_1703464_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703464_6;
    c_1703464_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zx00z01x101x11zz010z10zxz0xxz01zzxxzzzzzzzzzxxzzxxxxxzxxxxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
