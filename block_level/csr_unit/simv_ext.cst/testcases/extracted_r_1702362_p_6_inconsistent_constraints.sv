class c_1702362_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702362_6;
    c_1702362_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1x01zx0zx0x11zxz11z0011zzzz011xxzzxzzxxzzzxzxzzxxzxzxxzzxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
