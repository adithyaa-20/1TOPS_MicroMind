class c_1702679_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702679_6;
    c_1702679_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10zz1100z1x11x1z11x100xxxz0zxzzzzxzxxzzxzxxzzxzxxzzxxxzxxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
