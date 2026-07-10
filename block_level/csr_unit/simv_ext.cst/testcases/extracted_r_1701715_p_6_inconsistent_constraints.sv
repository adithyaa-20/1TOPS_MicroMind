class c_1701715_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701715_6;
    c_1701715_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z1x0zxzzz0111x0xzx0x0xx1z0zxz1xzzxzxzzxxzxzzzzzzzxzxzzzxzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
