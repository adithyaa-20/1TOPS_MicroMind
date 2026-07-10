class c_1704809_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704809_6;
    c_1704809_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxxz0z1010xxz0x0x0xx0xx0zx1x00zzzxxxxzzxxzzxxxxzxxzxxxxzzxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
