class c_1704288_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704288_6;
    c_1704288_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxzxz010x0xzz1z1zz10zz00z10z01zxxxzzzzxzzzxzxxxzzxzxzzzzxxxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
