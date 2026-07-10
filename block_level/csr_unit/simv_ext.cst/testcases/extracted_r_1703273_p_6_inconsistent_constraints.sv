class c_1703273_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703273_6;
    c_1703273_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10zz111zzx10z010zx1zzx0z1zxx1x11xxzxxzxzzzxzxxxxzzzzxxxzzzzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
