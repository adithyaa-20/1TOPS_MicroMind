class c_1702265_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702265_6;
    c_1702265_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x11x1x0z111z1x1xxxz01zx1zx000x1xxxzxzzxzxzzxzzzzxzxxxxzxxzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
