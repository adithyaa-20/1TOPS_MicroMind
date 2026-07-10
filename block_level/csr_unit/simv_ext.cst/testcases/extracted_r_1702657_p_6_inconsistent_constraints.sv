class c_1702657_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702657_6;
    c_1702657_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x001x111100100z0x0zx1101xxzz0001xzxxxxzzxzzxxzxzzzzxzzzxzzzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
