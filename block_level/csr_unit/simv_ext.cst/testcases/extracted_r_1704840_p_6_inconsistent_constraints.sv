class c_1704840_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704840_6;
    c_1704840_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z1zx1110zzz1z0xz1z0z01xz110x11xxxxzxxzxzxzzxzzzxxzzxzxzxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
