class c_1700312_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700312_6;
    c_1700312_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx0xx0xxz1z00zx1z0x001zz10z00xzxzzzxxxxxzzxzxxzzzzxxxzxxxxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
