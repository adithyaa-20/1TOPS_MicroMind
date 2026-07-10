class c_1703611_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703611_6;
    c_1703611_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zz1100zxz01100z0zxx1zz00xzxxz10xzxzzxzxxxxxxxzxzxzxxxzxzxzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
