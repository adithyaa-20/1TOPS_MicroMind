class c_1703931_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703931_6;
    c_1703931_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zxx10z1z0zx111x111xxxxxz0z000xzxzxzzxzzzxxzxzxzxxzxxzzxzzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
