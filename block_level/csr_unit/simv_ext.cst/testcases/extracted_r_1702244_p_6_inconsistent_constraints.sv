class c_1702244_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702244_6;
    c_1702244_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11111x101x111z00xxzx0x10z0xx1z0xxzzzxzxxzxxxxzzzxxxxzxxxzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
