class c_1701989_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701989_6;
    c_1701989_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z0z0xxxx01zx0z1z0zxzz110xx111xxzzzxxxxzzzxzzxzzxzxxzzzxzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
