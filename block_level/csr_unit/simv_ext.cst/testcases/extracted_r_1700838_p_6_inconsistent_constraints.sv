class c_1700838_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700838_6;
    c_1700838_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx1xx0xx01zxxx0x100x0zxz1z10zz1zzzzzxxzzzzzzzzzxzxxzxxzzxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
