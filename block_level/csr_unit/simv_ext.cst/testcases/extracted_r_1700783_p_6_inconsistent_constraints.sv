class c_1700783_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700783_6;
    c_1700783_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x101zzzx10z1x010x1xx01zx1xzzz1zzxzzzzxxzzzzzzxzzzxzzxxxzzxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
