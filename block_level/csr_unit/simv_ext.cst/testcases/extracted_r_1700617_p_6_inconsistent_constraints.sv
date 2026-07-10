class c_1700617_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700617_6;
    c_1700617_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11111zzx1xzxxx1x1z01zz1z10xz1z1xzxxzzxzxzxzzzxxxxzxzzxxzzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
