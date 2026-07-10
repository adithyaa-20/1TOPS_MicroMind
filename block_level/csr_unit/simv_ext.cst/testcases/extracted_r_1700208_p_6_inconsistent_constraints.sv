class c_1700208_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700208_6;
    c_1700208_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xx1001xz011x0x00zzx1xxzz11xxz0zxzxzxzzzxzxxzxxzzxzzzxxxxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
