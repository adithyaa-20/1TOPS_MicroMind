class c_1702257_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702257_6;
    c_1702257_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z011xzz100z0xx0zx1x110zz001zz1x1zzzzxxzzzxxxzxzzzxzxzzxzzzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
