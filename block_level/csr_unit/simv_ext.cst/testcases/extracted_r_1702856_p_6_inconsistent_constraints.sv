class c_1702856_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702856_6;
    c_1702856_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x00zzzx1z10x0xx100xx0xx1zx1x011zxzxzzzxzxzxzxzxzzxzxzxzzzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
