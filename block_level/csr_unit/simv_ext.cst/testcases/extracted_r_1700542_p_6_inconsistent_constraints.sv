class c_1700542_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700542_6;
    c_1700542_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01x1x0z1110xxz01zz110x0zx00zzxxzxxzzzxxxzzzzzxzxzzzxxzxzzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
