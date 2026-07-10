class c_1702525_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702525_6;
    c_1702525_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xz1x0zzx0xz1xzz0101xz1xxx1xzz11xzzzxzxzxxxxxzxzzxzzxzxxxzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
