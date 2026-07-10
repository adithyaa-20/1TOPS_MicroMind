class c_1705052_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705052_6;
    c_1705052_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zx0x1000zx0x01zx0x1x011xxz010xxzzxxxxzxzzzxxzzxxzzzzzxzxzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
