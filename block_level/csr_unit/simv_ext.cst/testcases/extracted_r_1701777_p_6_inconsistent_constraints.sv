class c_1701777_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701777_6;
    c_1701777_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z01100011011zzx1z0xx011101001zxxzzxzxxzzxzzzxxxxzxxxzxzxzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
