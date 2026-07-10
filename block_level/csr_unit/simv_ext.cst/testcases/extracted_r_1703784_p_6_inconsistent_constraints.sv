class c_1703784_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703784_6;
    c_1703784_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x110z0zxx0zxzxzxx1x0zzxz01zzz1xxzxxzzxzxxxxxzzzzzzxzzxzxxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
