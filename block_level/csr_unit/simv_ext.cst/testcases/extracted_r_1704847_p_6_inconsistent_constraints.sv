class c_1704847_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704847_6;
    c_1704847_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0zzz01x0z101x10z1x1xz1zx0xx111xzxxxxzxzxxzzzxxzxxzxzxzzxzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
