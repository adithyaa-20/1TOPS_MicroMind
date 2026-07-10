class c_1704842_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704842_6;
    c_1704842_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z110xzxzz1101xz0z1x0z1010010zzxzzzxzzxxxzxxxzxzzzxzxxzxzxzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
