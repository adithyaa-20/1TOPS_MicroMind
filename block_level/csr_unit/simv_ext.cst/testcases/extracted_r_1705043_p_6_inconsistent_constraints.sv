class c_1705043_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705043_6;
    c_1705043_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz01111xzzxx00zz00x0x1x1z011zx1xzzzxzzzzxzxxzxxzxxzzxzzzxxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
