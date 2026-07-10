class c_1702187_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702187_6;
    c_1702187_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x0xz11zxxz01zxz1110010x0x11z01xxzxzxzzxzzxzzzxzxzzzzxxzzxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
