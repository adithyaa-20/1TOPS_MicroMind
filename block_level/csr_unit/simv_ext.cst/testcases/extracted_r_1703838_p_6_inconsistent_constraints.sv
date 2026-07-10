class c_1703838_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703838_6;
    c_1703838_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zzz0z0xxxx1zzz000xx1zzx11x0z10zxxxxxzzzzxxxxxxzzzxzzzxzzzxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
