class c_1702612_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702612_6;
    c_1702612_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx1z1zx01xzx0xz011x11x1x011zx01xzzxzzzzzzzxxzxzzzxxzzzxzzzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
