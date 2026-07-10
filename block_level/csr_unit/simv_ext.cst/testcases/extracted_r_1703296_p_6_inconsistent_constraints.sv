class c_1703296_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703296_6;
    c_1703296_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x11x1xzz1zx0xx00001xxz0z0x010xzxzzzzxzxxxzzxzxzxxxxzzxxxxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
