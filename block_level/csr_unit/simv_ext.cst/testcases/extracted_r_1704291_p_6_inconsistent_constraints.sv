class c_1704291_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704291_6;
    c_1704291_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zzz011z0z1z0zz1xzxx0x0xx00010zxzxzxzzzxxzxxzxzxxzxzzxzxxzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
