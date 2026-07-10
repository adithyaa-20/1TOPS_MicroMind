class c_1703265_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703265_6;
    c_1703265_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z110xx1x011x11xx1z11z1zxz0xxz0z0xxzzxzzzzxxxxzzzxzzzxzxxxzxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
