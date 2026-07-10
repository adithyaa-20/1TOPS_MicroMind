class c_1700433_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700433_6;
    c_1700433_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxzz1x1zx1zz0z00xxx0z1x1z0x01zz1xxzxxzzzxxxxzxxxzzzxxzxxzxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
