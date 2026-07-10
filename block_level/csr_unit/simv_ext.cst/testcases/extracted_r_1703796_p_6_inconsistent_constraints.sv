class c_1703796_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703796_6;
    c_1703796_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11z111xzzz100z1z010xx1z0x0xx1z1xzxzxxzxzxxzzxzzzxzxzxxzxxzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
