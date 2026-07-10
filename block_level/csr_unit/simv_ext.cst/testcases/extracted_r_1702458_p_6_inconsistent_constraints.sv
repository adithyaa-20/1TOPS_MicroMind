class c_1702458_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702458_6;
    c_1702458_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0zz011111zx1x0x11z00z0zxxxz010xxxxxxxzzzzxxxxxxzxzxzzxzzxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
