class c_1702967_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702967_6;
    c_1702967_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0x11zz10xz0x1x1xzzzx10zxz001z1xxxxxxxzzxxxxzxxzzzzxzxxxzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
