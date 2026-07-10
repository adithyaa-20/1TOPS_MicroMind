class c_1700301_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700301_6;
    c_1700301_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x100100z1z0xxz0101xx1xxzz00x111zxxzzzxzxzxzzzzzxzxxzzxzxzxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
