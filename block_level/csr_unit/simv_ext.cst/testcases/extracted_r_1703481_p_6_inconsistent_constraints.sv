class c_1703481_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703481_6;
    c_1703481_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11x1z1z010111zz1x0zxz01xxzzx1x0xzzxzxzzzxzxxxxzxxxzzxxzzxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
