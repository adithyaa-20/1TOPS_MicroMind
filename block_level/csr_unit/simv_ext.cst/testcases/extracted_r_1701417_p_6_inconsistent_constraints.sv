class c_1701417_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701417_6;
    c_1701417_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x11100zz0zz1x110z1zxxxzx01110z0zzzzxzxxzxzzzzzxxzxzzxxzzzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
