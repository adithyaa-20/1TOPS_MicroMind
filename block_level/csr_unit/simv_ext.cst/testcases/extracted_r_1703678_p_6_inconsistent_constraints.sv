class c_1703678_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703678_6;
    c_1703678_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1zzx100xzz1011x1zx01xz01zz0zxz0zxzzzxzzxxxxzxzzxxxxxxzzxxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
