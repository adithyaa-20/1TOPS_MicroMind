class c_1701955_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701955_6;
    c_1701955_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011zxz0x11z1xxzx1xxzxzz00x01x1z1xzxxzzzzxxzxxxxxxzzxxzzzzxzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
