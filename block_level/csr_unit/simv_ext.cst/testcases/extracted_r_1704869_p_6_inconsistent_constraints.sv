class c_1704869_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704869_6;
    c_1704869_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xzz1xx111x1xz0zz1z0zx1z111zxz0xzxxzxxxxxzxxxxxzxxxxzxxxxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
