class c_1704475_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704475_6;
    c_1704475_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1x101zx000x0xx011zxzx0xxzxzx0xzxzzzxzxxxzxzxzxzzxxxzxxxzxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
