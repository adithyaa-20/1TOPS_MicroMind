class c_1704790_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704790_6;
    c_1704790_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z10zxx0x01zx0z10x1zzxz110110xzzxxxxzzxzxzxxzzzxzxzxzzxzzzzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
