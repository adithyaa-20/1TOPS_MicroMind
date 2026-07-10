class c_1703589_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703589_6;
    c_1703589_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1zx10z11xxxx11011z1xx11x1x0zzzzzxzzzzzxxxxxzzzxzxzxzzzxxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
