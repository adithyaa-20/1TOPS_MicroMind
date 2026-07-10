class c_1702540_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702540_6;
    c_1702540_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz00xzxzz000x1z1z0001xx111x0xx0zzzzxzzxzzxxzzxxzzzxzzxzxzzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
