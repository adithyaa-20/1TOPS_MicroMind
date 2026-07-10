class c_1701114_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701114_6;
    c_1701114_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x000x1x101xz11zz111x11x011zxz0xxzzxzxxzxxxxxzxzxzzzxxzzxxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
