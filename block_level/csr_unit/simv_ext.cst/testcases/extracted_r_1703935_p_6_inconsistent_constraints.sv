class c_1703935_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703935_6;
    c_1703935_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x011xxz1xzx10z1x1x01zz01xx0xz0z1xxzzxzxzzxzzzxzxzxzzxxzzzzzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
