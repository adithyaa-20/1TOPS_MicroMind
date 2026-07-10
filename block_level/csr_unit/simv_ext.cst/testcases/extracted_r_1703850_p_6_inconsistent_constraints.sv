class c_1703850_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703850_6;
    c_1703850_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx10z0010z0xx1xxx0010011xxzz11xxzzzzxzzxzxxxzzzzxzxzxzxzzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
