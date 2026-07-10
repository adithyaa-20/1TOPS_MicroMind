class c_1701877_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701877_6;
    c_1701877_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z11z101xz11xz1z1zz1x01xx1xx1xzxzxxzxxzxzxzzzzxxzzzxzzxzzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
