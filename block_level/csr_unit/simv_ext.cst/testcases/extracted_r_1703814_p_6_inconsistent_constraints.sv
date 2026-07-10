class c_1703814_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703814_6;
    c_1703814_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zxz00z1010x110x01xzz1x1zzxz0xxxzzxzxzzxxxxxzxzxzxxzxxzxzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
