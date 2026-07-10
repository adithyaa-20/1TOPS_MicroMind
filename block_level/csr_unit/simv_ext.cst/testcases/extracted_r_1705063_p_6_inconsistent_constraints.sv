class c_1705063_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705063_6;
    c_1705063_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110z0zx0zz1xxz0z0x111x01zz0z1x0xxzxzxzxxzxzxxxzzxzxzzxzzzxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
