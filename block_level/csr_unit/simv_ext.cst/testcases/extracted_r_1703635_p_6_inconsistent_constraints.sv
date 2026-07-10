class c_1703635_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703635_6;
    c_1703635_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzzz1zx1xzx01zxzx1z0xzxzx1011zx1zxzxxxzzxzxzxzxzxxxxzzzzzxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
