class c_1702500_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702500_6;
    c_1702500_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10zzz1z0z01xz10zx0z001x1x0xz1x0zzzzxxzxzxxxxzxzxzxzxxzzxzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
