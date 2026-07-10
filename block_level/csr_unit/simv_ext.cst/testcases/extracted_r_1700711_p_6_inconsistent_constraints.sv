class c_1700711_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700711_6;
    c_1700711_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01111xxxz0zz0x1z0xx001xzz0zz0x1xzzzzxxxxxxzzzxxxxxxxzzxxzzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
