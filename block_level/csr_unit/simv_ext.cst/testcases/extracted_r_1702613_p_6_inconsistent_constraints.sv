class c_1702613_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702613_6;
    c_1702613_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xx00111x11xx110zx0zxz0z01xxxz0xzzzxzxzzzxzxzzzzxzzxzzxzxxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
