class c_1701168_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701168_6;
    c_1701168_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11110xz0x0xxx0z001x1zz0zzxxx0z0xxzxzxzxzzzzzxzzzxzzxxzxzxxzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
