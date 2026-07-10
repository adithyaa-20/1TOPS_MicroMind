class c_1704351_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704351_6;
    c_1704351_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00x1101zx0x0zxxz0zxz111zz0x1z1zxzzzzzxxzzxxzxzzxzzxzxzxzzzzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
