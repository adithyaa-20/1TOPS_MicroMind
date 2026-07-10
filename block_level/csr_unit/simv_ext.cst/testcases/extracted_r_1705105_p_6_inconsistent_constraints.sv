class c_1705105_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705105_6;
    c_1705105_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101zzzzx0z0xz0xz01z0xz0z10z01011xzxxxzxzxxzzxxzxxzzzzxxzxxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
