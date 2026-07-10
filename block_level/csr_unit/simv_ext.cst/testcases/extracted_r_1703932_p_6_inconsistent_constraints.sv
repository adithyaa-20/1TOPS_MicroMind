class c_1703932_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703932_6;
    c_1703932_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1xxx1x10x1001x1000xz1z100xzz0xxzxzxzxzzxxzzzzxxzzxzzzzzzxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
