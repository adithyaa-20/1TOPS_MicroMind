class c_1700952_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700952_6;
    c_1700952_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10011zxz000x0z100x110zz010zzxzzzzxzxzzzzzxzxxzzxzzzxzzxzzzxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
