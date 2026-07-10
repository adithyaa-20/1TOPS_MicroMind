class c_1702778_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702778_6;
    c_1702778_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110000x01101xx00zzz0z0z011zz0x0zzxzzzxzxzxzxzxxxzxxzxzzxxzxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
