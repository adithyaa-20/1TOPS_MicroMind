class c_1700118_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700118_6;
    c_1700118_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0011xxz1010010x1z1xxzx1111z0101zzzzxxzzxzzzzxzxzzzxzxzzxxxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
