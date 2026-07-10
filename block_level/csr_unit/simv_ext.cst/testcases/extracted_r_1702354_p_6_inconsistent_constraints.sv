class c_1702354_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702354_6;
    c_1702354_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z1xzxz0x1x000zxxxzzxxxxx0x011xzxzzxzzxxzzzxxzzxxzxxzzxzxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
