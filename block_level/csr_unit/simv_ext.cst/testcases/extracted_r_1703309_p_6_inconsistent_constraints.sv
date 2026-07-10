class c_1703309_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703309_6;
    c_1703309_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10zz11zzx01z0x1xz1z0xx0z0x11z1xzzzzxzxxxzxzxxxxxxzxzxxxxxxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
