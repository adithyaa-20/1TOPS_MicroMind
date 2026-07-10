class c_1703811_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703811_6;
    c_1703811_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0xz00z0x0xx11x00111z1zx1xzz001xzxzzxzxzzzzxxzxzxxzzzzzxxxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
