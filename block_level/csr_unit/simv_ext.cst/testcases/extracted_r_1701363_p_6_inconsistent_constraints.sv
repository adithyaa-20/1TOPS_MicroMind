class c_1701363_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701363_6;
    c_1701363_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zz00zz1xzx0x001zzz1zxx0xx11x11xzzzxzxzzzxxzxxxxzxzzzxzzzxzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
