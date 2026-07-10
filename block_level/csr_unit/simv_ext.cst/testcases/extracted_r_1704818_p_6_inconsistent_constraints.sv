class c_1704818_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704818_6;
    c_1704818_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz01zxx1z00z11x0z10zzx1x00zz10z0zxxxxzzzzzzzxxxzxzzxzxxxxxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
