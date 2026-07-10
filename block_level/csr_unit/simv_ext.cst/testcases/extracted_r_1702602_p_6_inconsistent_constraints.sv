class c_1702602_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702602_6;
    c_1702602_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxzzxx0xzzz0100x101xxz1x01zzx10xxzzzxzxzzxzxzzxxzzzzxzzzxzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
