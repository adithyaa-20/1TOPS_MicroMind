class c_1702577_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702577_6;
    c_1702577_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0001z10111z11zx10101z1x01x01x0zxxzzxzzxxzxxxzxzzzzxxxxzxxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
