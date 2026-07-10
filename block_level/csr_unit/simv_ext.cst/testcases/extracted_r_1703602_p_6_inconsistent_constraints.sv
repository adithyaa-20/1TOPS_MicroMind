class c_1703602_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703602_6;
    c_1703602_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xxxzzxx1x0zxz010z0111011xzz1xxzzxxzzxzxxxxxxxzxzxzxxxzxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
