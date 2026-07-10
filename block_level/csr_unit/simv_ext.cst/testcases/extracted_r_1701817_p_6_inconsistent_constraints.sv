class c_1701817_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701817_6;
    c_1701817_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx1zx11x000xx1xzzxxx0zz11z0zz110xzxxxxzzzzxzzxxzzxxxxxxzzxxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
