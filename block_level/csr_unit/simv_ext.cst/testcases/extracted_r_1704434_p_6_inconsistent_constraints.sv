class c_1704434_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704434_6;
    c_1704434_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10x0100xx1x0zx01zxz1zz10zxxx0x00zzxzzxzxxzzzzxzxxxxzxxzzzxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
