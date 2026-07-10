class c_1702237_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702237_6;
    c_1702237_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111zxz00111101001x101xz0z0001111zzxzzzzzzxzxzzzzxxxzxxzzxxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
