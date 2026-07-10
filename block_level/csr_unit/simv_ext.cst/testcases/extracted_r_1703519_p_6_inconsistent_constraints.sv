class c_1703519_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703519_6;
    c_1703519_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11xzxzxz011z1z1zz11111001zz0111zzzzxxzzzxxzxxzzxxxzxzzxxzxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
