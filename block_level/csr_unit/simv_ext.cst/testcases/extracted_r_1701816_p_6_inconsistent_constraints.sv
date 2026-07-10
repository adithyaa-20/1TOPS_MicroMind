class c_1701816_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701816_6;
    c_1701816_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1xxx00zz0x0111zx10zz0xz1x000x11xzxzxxzzxxzzzxxzxxzzzxxzzxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
