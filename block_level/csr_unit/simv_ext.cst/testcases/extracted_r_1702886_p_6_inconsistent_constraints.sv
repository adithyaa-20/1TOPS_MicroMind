class c_1702886_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702886_6;
    c_1702886_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xxxzzz000x0z0xzz1100x0z1xz0x11xxzzzxxxxzzzxxxxxzxxzzzxxxxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
