class c_1700788_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700788_6;
    c_1700788_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxz1x0xx1xxx0zz0100z0xxz00z10xxxzzxxxxxzzzxxxxxxxzzzzzzxxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
