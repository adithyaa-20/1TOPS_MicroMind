class c_1703108_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703108_6;
    c_1703108_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0z01zx01x0z00z0z10z1110x1z11z1zzzxzzxzxxxzzxzzzzxxzzxzxxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
