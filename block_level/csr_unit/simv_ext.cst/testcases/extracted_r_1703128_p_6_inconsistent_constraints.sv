class c_1703128_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703128_6;
    c_1703128_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx00x1zx1100zz0xx1x011z1zz1xx011xxxzxxxzzzzxxxzxzxzzzzzzxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
