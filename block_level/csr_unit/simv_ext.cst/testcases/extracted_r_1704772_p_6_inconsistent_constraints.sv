class c_1704772_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704772_6;
    c_1704772_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zx0xz0x0xz11z0xx01zz11z01xxzx00xzxxzxzxxxxxzxxxzxxxxxzxzzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
