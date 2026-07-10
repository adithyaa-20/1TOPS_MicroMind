class c_1703183_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703183_6;
    c_1703183_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0x11z0xxz1xzzz0xx1xx1xz01x1xxzzxxxzzxxzxzzxxzxxzxxxzzxzxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
