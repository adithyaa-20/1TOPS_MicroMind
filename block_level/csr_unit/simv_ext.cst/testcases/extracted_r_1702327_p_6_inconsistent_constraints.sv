class c_1702327_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702327_6;
    c_1702327_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x11z1x0xx1xx1x0xx11100zx00zxx1xzzxzxzzzxzzzxzzxzxxzzzzxzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
