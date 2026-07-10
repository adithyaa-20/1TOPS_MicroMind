class c_1701612_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701612_6;
    c_1701612_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzx011x11xxzz0z100x0001z0zx0zx1zxxzzzxxzzzxzxxzxxzzxxzxzxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
