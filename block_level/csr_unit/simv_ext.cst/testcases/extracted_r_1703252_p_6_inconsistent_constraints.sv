class c_1703252_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703252_6;
    c_1703252_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "000x0101xxz0z0xx1zxzx1x1101zzxzxxzxzxzxzzzzzzzxxzxxxzxxxzzzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
