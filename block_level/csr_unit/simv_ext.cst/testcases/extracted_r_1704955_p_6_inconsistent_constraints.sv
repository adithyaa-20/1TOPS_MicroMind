class c_1704955_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704955_6;
    c_1704955_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zz0xzx0zxx001xx1x010x010x0xzz1xxxxxxzxxxzzxxxxxxzzzzzzxzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
