class c_1704914_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704914_6;
    c_1704914_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x010zzzzx1x01zx110z1xx0xz11x0100xxxxzxxzxzxzzxxxzzxxzxxzzzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
