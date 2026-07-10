class c_1701324_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701324_6;
    c_1701324_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx111x0zxz11x000z1x1zx111z1xz00xzxxzxzxzzxzzxxzzxzzxxzzzxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
