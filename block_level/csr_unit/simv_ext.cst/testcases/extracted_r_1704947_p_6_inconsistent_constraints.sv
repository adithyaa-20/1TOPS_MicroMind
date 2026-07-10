class c_1704947_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704947_6;
    c_1704947_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0111xzz1z100zxz1xx101111xz10z0xxzxxxzzxxzzzzxxxzxzzzzxzzxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
