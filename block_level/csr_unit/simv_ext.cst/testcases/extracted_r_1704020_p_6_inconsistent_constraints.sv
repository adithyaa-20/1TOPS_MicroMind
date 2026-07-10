class c_1704020_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704020_6;
    c_1704020_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "010zx00x1z001zz01000zxx0z0100000xzzzzzzzxxzzxzzzxzxzxxzxzxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
