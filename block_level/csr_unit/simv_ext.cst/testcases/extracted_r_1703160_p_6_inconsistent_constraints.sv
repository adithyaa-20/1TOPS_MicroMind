class c_1703160_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703160_6;
    c_1703160_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz0x0zx000101zzxx1011xxxx0x00xzzzzxxzzxzxzxxzzzzzzxzzzxxzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
