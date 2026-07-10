class c_1703142_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703142_6;
    c_1703142_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zx1x11101z001x110z11zxzxz1x1xzxxxzzxxxxxzxzxzxzxzzzzxzzxxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
