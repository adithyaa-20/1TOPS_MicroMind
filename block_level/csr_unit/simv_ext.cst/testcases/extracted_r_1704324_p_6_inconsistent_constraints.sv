class c_1704324_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704324_6;
    c_1704324_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx01xz111z0z0z0xxz1z0xxx1zx01zzzzzxxxzxxxxxzxxxzxxzxxxxxxzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
