class c_1700811_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700811_6;
    c_1700811_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z0xx1z111xz0110xxz0z0x00z0zzz0xxzzzzzxxzxxxzxzzxxzxxxxxzxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
