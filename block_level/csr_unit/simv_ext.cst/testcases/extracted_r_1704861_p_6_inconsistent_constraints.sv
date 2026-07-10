class c_1704861_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704861_6;
    c_1704861_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xzz0x0zxxxxzx01zx0z0x00xx10x00xxzxxzzzxzzxzzxzxzzxzxxxzzzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
