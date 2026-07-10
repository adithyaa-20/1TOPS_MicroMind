class c_1701225_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701225_6;
    c_1701225_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xxz11z10010xxzx110x1zx0xz1100zzzxxxxxzxxxzxxxxxxxzzzzzxzzxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
