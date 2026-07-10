class c_1704864_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704864_6;
    c_1704864_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xxz11zzzz1100x0x00zz000x1z1z10xzzxzzzxzxzxxzzzzxxxzxxxxzzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
