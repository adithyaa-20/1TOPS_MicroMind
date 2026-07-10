class c_1700678_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700678_6;
    c_1700678_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z111z0xx0z0x1zx00x101zxxxz1z0011xxzxxzzzzzxxxzxxxxxxzxzzxzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
