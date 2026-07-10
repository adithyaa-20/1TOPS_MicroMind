class c_1704646_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704646_6;
    c_1704646_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11101111xxz1z00xx0xz0011xz0x1x0xzzxxxzxxzzxxzxzzzxxzxxzxxxzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
