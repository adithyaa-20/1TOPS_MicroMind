class c_1701953_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701953_6;
    c_1701953_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11zz0xx1z000z00zzzz1xz1z0110z0zzzxzzzzxxxzzxxzxxxxzzxxzxxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
