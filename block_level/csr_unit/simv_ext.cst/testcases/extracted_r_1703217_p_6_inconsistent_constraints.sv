class c_1703217_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703217_6;
    c_1703217_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z111z01x1z0x10z1zzz1111x1zz0zxxxxzxzxxzxxxzxzxxzxxzzzzxzxxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
