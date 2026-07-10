class c_1703696_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703696_6;
    c_1703696_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1zzz0z1xzx10x11xx00x1z01zz0zxzzzzxxzzxxzzxxzzzxzxzxzxxzxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
