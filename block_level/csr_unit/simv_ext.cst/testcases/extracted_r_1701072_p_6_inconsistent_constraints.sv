class c_1701072_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701072_6;
    c_1701072_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxz1z100z1z10zzx0z0zzxzzxx0z01zzzzzzzxzzzxxzzzzxxzxzxxxxzxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
