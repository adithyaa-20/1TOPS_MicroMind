class c_1701956_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701956_6;
    c_1701956_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzzxz01x1xzxx10z0zx1z001xzz01zz0zxzzzxxxzzzxzxzzzzxxzzxzzzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
