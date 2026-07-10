class c_1704367_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704367_6;
    c_1704367_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xxzxz1001z0xz0z001xx0111x1zxz1zxzzxzzxzzxxxzzxzxzzzxzzxxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
