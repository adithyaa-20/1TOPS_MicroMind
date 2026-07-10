class c_1702706_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702706_6;
    c_1702706_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01100x10x0x00zx10xzzz11x00z10100xzxzxzzzzxxzxxxzxxxxxxxzzxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
