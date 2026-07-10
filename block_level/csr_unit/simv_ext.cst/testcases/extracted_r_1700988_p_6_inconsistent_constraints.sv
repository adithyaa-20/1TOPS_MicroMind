class c_1700988_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700988_6;
    c_1700988_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz010010zz001x1z1xzzzz001zzx10x0xxxzzzzxxzzxxxxzzxzzxzzxzxzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
