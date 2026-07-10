class c_1700366_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700366_6;
    c_1700366_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "100x1z1zxzz1zzxz01xz00zzzz11x1x0zzxzxxzzxzzxxzxxxxxxzzxxzzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
