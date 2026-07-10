class c_1700880_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700880_6;
    c_1700880_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz01x10zxxz10x1xzxxzzzzz0xz1xz1zzxzzzxzzxxxzxzxzxxxzxxzzzzzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
