class c_1702044_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702044_6;
    c_1702044_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz10z01zxx1010zx0x0zxx0010x0zx1zzzxxzzxzzzxxxzzzxzzxzzzxzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
