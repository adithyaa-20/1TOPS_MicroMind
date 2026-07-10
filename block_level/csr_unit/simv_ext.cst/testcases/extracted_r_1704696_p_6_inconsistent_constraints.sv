class c_1704696_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704696_6;
    c_1704696_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1z000x11xx000zz0z1x1001xzxx001xxzxxzzxxzzxzxxxzxzzxxxxzxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
