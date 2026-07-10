class c_1700110_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700110_6;
    c_1700110_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z010zxx1x0xxzz0zxzzxx0x1110z10zzzzzxzzzzxzxzxzxxzxzzxzzxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
