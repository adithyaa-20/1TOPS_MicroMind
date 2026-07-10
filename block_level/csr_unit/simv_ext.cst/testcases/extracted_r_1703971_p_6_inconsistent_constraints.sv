class c_1703971_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703971_6;
    c_1703971_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11zx10xzx1zz00x0xz0x0x11xxz1011xxzxzxzzzxzxzzxxzxxzzxzzzxxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
