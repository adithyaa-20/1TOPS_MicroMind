class c_1705034_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705034_6;
    c_1705034_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11z1z110z111x0111zxxz010xzz1111zzzxxxxxxzxzzzxxzzzzxxzzxzzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
