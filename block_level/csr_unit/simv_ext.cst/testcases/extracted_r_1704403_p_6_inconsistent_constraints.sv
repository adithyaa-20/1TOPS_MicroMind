class c_1704403_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704403_6;
    c_1704403_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xx000z110z0z11z1xxzx00x1xzz1xxxzzzxzzzxzzxxxzzzzxxxzzzxxzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
