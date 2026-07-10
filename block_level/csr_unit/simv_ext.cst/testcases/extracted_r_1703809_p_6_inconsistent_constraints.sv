class c_1703809_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703809_6;
    c_1703809_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zx0zz1x1x0x00xx10zx0x000110x11xxxzxxzzxxzxxzzxzxxzzxxzzzzzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
