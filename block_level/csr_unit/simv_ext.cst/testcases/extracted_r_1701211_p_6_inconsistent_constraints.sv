class c_1701211_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701211_6;
    c_1701211_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz0z0zxzxz000x0001xz0z0x0z1zx10xzxxzzxxxxxzzzzzxxxzxzzxxzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
