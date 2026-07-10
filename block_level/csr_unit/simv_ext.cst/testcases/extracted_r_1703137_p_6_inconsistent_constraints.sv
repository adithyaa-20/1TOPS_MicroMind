class c_1703137_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703137_6;
    c_1703137_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z1z01110z11zx1z1x1xxz1z11z010xxxxxzxxzzzzzzxzzzzzxxxzzzxzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
