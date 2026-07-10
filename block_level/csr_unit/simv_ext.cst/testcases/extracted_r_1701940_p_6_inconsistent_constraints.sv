class c_1701940_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701940_6;
    c_1701940_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001x1zxzzxxz1zzz0101z0zz0xz1x0z0xxxxxzxxxzxxxxxzzxzxzxxzzxzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
