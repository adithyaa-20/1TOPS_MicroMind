class c_1704104_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704104_6;
    c_1704104_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxxxxz0111x0z1z0011x00z1111zx01xzxzxxzzxxxxxxxzxxxxxxzzzxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
