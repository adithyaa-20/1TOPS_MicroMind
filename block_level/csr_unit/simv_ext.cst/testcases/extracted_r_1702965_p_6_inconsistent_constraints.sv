class c_1702965_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702965_6;
    c_1702965_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xxxxzxxz0z10zz01x10xz110xx1x00zxxzxzzzzxxxzzzxzxxzzzzxxxxxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
