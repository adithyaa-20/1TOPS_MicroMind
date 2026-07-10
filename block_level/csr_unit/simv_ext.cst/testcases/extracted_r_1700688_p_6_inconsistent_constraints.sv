class c_1700688_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700688_6;
    c_1700688_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1xx10xx110z0xxzz1001xzx100z011zxzzxxzxzzxxzxxxxxxzzzxxxxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
