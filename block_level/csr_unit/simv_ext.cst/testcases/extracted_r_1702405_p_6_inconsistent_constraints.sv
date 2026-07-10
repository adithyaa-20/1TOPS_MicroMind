class c_1702405_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702405_6;
    c_1702405_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00zx10zz1z000110x0xx001zx000000xzzxxxzzzzxzzxxzxzzxzzxxzxxxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
