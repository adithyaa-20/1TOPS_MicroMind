class c_1700680_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700680_6;
    c_1700680_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz01z0z1z0110zz0z11zz0xx0x10xx0zzzzzzzzzxzzzxzzxzxzzzxxxxzxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
