class c_1703569_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703569_6;
    c_1703569_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxxzzxzz1z0xx10z1xz101110z010xz0zzxxzxxxzzzxzxxzxxxzxzzzzxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
