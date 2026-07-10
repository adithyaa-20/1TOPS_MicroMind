class c_1700081_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700081_6;
    c_1700081_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1zzzzx000xx1z1z11z1z1zz1z101z0zxzzzxxzxzxxxzzzxzzzxzzxzxxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
