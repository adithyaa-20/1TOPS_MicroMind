class c_1700227_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700227_6;
    c_1700227_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z01zx1xx1zz01x1zx1z11xzx00zxz0xzzzzzxzxzzxzxzxxxzxzzzxxzzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
