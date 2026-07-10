class c_1703480_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703480_6;
    c_1703480_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11z00x1z1x1xzz0z101x0xzzz00xxxxxzzxzxzzzxzzzzxzzzxxzzzzxzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
