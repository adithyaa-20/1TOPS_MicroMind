class c_1701153_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701153_6;
    c_1701153_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1000x011xz1xxz000zzxz1z1zx0xzzxzxxzzzxzzzxzzzxzxxxzzxxzzzxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
