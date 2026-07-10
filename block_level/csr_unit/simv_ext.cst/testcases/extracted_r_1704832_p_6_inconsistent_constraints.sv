class c_1704832_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704832_6;
    c_1704832_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zxzz0z00111x0z1zx0z101011z110zzzzxzxzxzzxzzxzzzzxzxxxzzxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
