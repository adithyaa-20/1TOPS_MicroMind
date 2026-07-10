class c_1704449_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704449_6;
    c_1704449_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx1z1zx01xz11zzzzz0x1zz0zx00xx1xzzxzzxzzxxzzxxzxxzzzxzxxxxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
