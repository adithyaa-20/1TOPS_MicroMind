class c_1703511_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703511_6;
    c_1703511_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zxxz0111z00z0x0zx01001x0111z10xzzxzzxxzxzzzxxzxzzzzzxxzzxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
