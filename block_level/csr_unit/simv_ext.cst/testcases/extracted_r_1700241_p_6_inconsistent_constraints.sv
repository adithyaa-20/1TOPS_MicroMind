class c_1700241_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700241_6;
    c_1700241_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0zx0x1xzx10z10xxzx00xxx011zx1zxzxxzxzxzxxxxzzzxxxxxzxxxzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
