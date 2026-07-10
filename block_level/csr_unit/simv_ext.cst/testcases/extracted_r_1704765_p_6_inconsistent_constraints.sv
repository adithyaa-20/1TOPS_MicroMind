class c_1704765_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704765_6;
    c_1704765_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxzx0xx0100xz1zxzzz100x1z0zx01xzzxzzzxzxzxzxxxxzzzxzxzxxxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
