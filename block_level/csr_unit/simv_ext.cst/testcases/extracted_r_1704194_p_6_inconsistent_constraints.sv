class c_1704194_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704194_6;
    c_1704194_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zx1x10z1000z1z1x10zz0z001x1x10zzxzzxzxxxzzzxxxzzzxzzxzzxzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
