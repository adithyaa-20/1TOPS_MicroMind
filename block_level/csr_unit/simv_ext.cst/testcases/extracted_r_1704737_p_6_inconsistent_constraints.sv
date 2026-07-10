class c_1704737_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704737_6;
    c_1704737_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxxxx1zxxx0x011zzz1zx1x11z0zz11zzzxzxzxzxzzxzxxxzxzxzzzzzzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
