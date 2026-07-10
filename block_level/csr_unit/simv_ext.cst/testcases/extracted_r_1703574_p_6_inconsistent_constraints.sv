class c_1703574_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703574_6;
    c_1703574_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz0xz01xxx01x1xxzz1110x11z1z01zzxxzxzzzzxxxxzxxxzzzzxxxxzxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
