class c_1703874_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703874_6;
    c_1703874_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zx00z1zxz10000zx1x10zxz1zzxxz0zxzxzxzzxzxzzzzxzzzxxzzzzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
