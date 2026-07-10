class c_1702804_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702804_6;
    c_1702804_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz0x11z0x1zz10z1xz0xx11x1000xz0xzzxzxzxxxxzzxxzxzxxzxzxzxxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
