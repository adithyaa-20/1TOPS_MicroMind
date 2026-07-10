class c_1704602_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704602_6;
    c_1704602_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zxx11110zz10x11x0xx110x1zzz1zxxxxzxxzxzxxzxzzxxzxxzzxzzzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
