class c_1702819_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702819_6;
    c_1702819_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxzx01x0x10xx0zx00x1z0100zx00zz1xzzxxxzzzzxxzxzxxxxzxxzzxxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
