class c_1703028_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703028_6;
    c_1703028_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z0x1000xx0xx1xxz0x110zxzzx1x11xzxzxxzzxxxxxzzzxxxzzxxzxzzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
