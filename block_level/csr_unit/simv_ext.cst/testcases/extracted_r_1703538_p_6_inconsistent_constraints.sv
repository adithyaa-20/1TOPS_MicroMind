class c_1703538_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703538_6;
    c_1703538_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x0x10z11z00xz0x1z1x0xx0x10zxx0zxxzxzxxzzxxzzzzzxzzxxxzzxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
