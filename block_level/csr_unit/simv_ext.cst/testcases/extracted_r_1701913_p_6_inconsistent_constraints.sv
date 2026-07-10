class c_1701913_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701913_6;
    c_1701913_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00z1z00z0xz11x0zx0xzzzz010x0010xzzxzxzxxxxxxzxzxxxxxzzxzzxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
