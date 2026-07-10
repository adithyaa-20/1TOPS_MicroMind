class c_1704073_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704073_6;
    c_1704073_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x011zxx0xx00x0zx110x00zxz1z1zzzxzzxzzxxxxzzxzzxzzxxzxxzzzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
