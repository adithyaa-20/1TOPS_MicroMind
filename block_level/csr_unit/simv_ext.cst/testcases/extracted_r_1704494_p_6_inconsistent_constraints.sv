class c_1704494_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704494_6;
    c_1704494_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz11x11zz010xzz0xzz011xx1zx0xx1zzxzzzxzzxxxxxzxzxzxxxzxzxzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
