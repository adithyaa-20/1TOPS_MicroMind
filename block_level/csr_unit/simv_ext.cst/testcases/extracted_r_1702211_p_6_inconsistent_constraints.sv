class c_1702211_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702211_6;
    c_1702211_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x00z110zxxxx000z0xzz1z1z101x11zzzxzzzxxxxxzzxzzzxxzzzxzzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
