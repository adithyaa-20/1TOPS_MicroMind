class c_1702548_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702548_6;
    c_1702548_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z000xx11z1xxz10z0xzx001010010zzxxxxxzzxzxzzxzzxzxxzxzzxzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
