class c_1701080_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701080_6;
    c_1701080_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11x01xxzz10zzz1xz00xzx0001x0001zxxzxxzzxzzzzzxxxxxzzzxxzzzzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
