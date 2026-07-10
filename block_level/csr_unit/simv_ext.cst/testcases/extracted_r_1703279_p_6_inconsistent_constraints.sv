class c_1703279_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703279_6;
    c_1703279_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0zx1xzxx100z10zx0x1zzxxx0x1xxxxxxzxxzxzxxzxxxzzxxzxzzzxzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
