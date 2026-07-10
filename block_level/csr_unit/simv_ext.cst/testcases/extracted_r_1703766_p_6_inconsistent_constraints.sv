class c_1703766_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703766_6;
    c_1703766_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10zxzz10xx00x100z1xx10x1zxz1z0xxzxzzzxxxxzxxxzzzxzxzzzxxxzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
