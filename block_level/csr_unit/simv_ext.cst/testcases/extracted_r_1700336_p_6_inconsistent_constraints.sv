class c_1700336_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700336_6;
    c_1700336_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz1z10110zx1zxx00x1x00x1xzx0zx1zzzxzxxzzzxxzzzxzzzxxzzzzzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
