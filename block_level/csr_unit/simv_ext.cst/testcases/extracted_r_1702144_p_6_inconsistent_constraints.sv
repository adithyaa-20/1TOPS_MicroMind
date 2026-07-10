class c_1702144_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702144_6;
    c_1702144_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz01x0xzx0x11x1x00xzxx1xx0z0xz0zzxzxxzzxxxzxzzzxzzzxzzzzzxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
