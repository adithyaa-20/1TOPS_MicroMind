class c_1704078_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704078_6;
    c_1704078_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xxzx000xz1zx01xx0xz0xxzz10111zzxxzxzzzxxzxzxzzxzzxxzxzzxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
