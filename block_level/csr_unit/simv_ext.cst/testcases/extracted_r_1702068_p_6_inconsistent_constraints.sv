class c_1702068_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702068_6;
    c_1702068_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx11xx0110z0zxxxz110z01x0011zz0xzxzzzxzxzxzxxxxzzxxxxxxxxxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
