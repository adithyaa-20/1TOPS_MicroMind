class c_1703619_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703619_6;
    c_1703619_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz0z1z1001xz10xzz11x1z0z11zx10xzxxxzzxzzzxzzzzzxzxxxxzzxxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
