class c_1705000_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705000_6;
    c_1705000_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z0z1010101xx010zxzz1z010x0110xzzzxxxxxxzzzzxxxzzxxzxzxzzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
