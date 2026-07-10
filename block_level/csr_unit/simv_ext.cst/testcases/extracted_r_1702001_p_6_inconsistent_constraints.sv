class c_1702001_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702001_6;
    c_1702001_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxzzxxx1z00z11z1xx1zz0x1xzz10xx0xxzzzzxzzzxzxzzxxzzxzzxxzzzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
