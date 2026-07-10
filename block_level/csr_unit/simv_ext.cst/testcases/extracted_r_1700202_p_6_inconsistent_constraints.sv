class c_1700202_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700202_6;
    c_1700202_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xxz01xx0zz10x1xx000x11zzxxzxz11xxxxzzzxzzxxzxzzzxzxxzzzzzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
