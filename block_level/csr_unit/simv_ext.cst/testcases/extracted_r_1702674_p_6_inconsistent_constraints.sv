class c_1702674_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702674_6;
    c_1702674_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11000zx0xx1x0xxxzz1x10101000x1zxxzzxxxxzxzzzxzxxxxzxzxzxzxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
