class c_1701063_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701063_6;
    c_1701063_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx110z0x00z000z1x10zzxz011x1xz0zzzxxxxzzzzzzxzxxxzxxzzxzzxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
