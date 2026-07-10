class c_1701180_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701180_6;
    c_1701180_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11xx1z00x1z110x1z11x0z1000xx1z0xxzxzxzxxxzzxzxzzxxzxxxxzxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
