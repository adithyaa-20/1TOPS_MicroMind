class c_1704894_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704894_6;
    c_1704894_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x10zx1zz1z0x10x11z011xxz1z001x0xxxxxxxxxxzzzzxxzxxxzzxxzzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
