class c_1705055_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705055_6;
    c_1705055_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzzx010z1x1xzxxz1xzzx01zx0zzz00xzzxzzxzxzxxzzzxzzxzzxzzzxzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
