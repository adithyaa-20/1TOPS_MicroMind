class c_1700928_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700928_6;
    c_1700928_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x0z0x11z1zzzx01z1z0z10z110zxx0zzxxxzxxxxzzxzxxxxzxzxzxxzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
