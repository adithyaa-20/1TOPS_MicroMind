class c_1704085_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704085_6;
    c_1704085_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xzx0zx0xz10zzzzxzz0x11xz0z001zzzxxxzzzxxxxxzxzzzzzxzzxxzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
