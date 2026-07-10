class c_1701296_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701296_6;
    c_1701296_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z1zzz111zx100zz011zz0x0100zxz1xxzxxxzxxzxzzzzxzzxxxxzzzzzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
