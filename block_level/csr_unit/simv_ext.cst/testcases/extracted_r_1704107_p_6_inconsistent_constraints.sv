class c_1704107_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704107_6;
    c_1704107_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x011xz10x1101xxz10x1xx1x000z1010xxzxzxzzxzzxzxzzxxzzxzzzxzzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
