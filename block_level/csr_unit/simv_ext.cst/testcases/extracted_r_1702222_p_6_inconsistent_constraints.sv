class c_1702222_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702222_6;
    c_1702222_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0z1zz1z0x11zz011100z11x01011z1zzzxxxzxxzzxzxxzzxzzxzzzxzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
