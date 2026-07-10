class c_1702874_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702874_6;
    c_1702874_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011z1x10z1zzxz10zx111z101zzz0x1zzxxxxzxzxxxzxzxxzzzzzxzzzzxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
