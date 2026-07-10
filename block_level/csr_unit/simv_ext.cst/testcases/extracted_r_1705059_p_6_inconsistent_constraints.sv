class c_1705059_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705059_6;
    c_1705059_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0z1x1x00zx00zx10zxz1zzx100xz0xzxzxzxxzxzxxxxxzxzxzzzzzxxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
