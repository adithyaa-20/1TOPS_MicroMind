class c_1702735_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702735_6;
    c_1702735_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111x0xzz0zx10x0x10x1z100x11zzzxxzzxzxxzzxxzxxzxzzzxzxzzzxzzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
