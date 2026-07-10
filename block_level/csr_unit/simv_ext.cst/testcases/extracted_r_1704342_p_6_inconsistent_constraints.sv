class c_1704342_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704342_6;
    c_1704342_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zx0x11zzz1zx00xxzz11z0001x0z11xzzxxzxzzxzxxzxzxxzxzxxxxzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
