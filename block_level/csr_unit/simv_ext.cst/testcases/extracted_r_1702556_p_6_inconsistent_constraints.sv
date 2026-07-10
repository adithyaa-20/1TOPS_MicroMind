class c_1702556_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702556_6;
    c_1702556_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx01x1z0zxz1z000xzz1z0z00zz10xxxzzzzzxxxzxxxxzzxzzzzzxxxxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
