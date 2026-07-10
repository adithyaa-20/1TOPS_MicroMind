class c_1704665_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704665_6;
    c_1704665_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xzz0x0x0xxzxx01x100zzz00zxx0zxzxzzxxxxxxxxxzzzxxzxzxzxzxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
