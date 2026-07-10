class c_1700099_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700099_6;
    c_1700099_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00001z0xz0zx10xzxx00zxx000z00000zxzzzzxxxzzxxzxxzzxzzzxzzzxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
