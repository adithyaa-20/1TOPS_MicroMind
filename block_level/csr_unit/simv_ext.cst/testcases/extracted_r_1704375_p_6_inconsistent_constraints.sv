class c_1704375_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704375_6;
    c_1704375_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0x100x0xx0zx011x110zzxx01x01x1xzxzxxzxxxxzxzzzxzzxzxxzzzzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
