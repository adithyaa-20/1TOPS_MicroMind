class c_1701420_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701420_6;
    c_1701420_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1z1x0x10z1z0z000xz1xzz00z01zxx1zzzzxxzxzzzxxzzzzxxzxzxzxzxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
