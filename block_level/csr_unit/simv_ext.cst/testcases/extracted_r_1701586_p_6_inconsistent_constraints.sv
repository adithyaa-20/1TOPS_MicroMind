class c_1701586_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701586_6;
    c_1701586_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z0xxz0zzz0zxz011z0xx00x011011zzxzxxxxzxzxxxxzzzzzzzxxxxzzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
