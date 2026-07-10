class c_1701287_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701287_6;
    c_1701287_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01x0xzx01x0100101z0xx0z01zxx0z0xxzzzzzxzzzxzxzxzxxxzxzxxzzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
