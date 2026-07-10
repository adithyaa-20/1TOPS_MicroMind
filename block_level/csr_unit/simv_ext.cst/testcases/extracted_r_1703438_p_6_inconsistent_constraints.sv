class c_1703438_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703438_6;
    c_1703438_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00101xzxxx1x1xx10x0zz0z001x11101zzxzxxxzzzxzxxxxxzzzxzxxzzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
