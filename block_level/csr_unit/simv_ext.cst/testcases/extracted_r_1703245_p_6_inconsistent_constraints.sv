class c_1703245_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703245_6;
    c_1703245_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z011101zz0xz10xzzzz1x1x1z0010z0zxzxxxxzxzzxzzzxzxxzzzzzxxzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
