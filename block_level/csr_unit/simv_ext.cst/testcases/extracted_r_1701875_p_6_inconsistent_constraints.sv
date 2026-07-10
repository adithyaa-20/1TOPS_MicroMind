class c_1701875_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701875_6;
    c_1701875_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz0x1101x0x0xx11zxx0z001xzxz11zzzzzxxzxzzzzzzzxzxzxzzxzxzzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
