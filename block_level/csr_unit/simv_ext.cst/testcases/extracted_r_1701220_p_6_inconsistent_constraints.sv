class c_1701220_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701220_6;
    c_1701220_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "010xx10x01xxx1zx0xxzz01zzx0xxxxzxzxzzzzxxxxxxzxzzxzxzxzxxxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
