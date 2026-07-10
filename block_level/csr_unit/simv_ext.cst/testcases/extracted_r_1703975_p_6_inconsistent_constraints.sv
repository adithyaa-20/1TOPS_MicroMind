class c_1703975_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703975_6;
    c_1703975_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0xxz1zz0z0z0z00010z10z111zz001zzxxxxxxzzzxzxzxxzxxxxzzxzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
