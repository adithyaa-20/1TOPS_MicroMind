class c_1705139_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705139_6;
    c_1705139_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00zx1z1z00zxz110z11xx0100xzx1z1zxxzxzxxxxzxxzxzxzxxxzxzzxzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
