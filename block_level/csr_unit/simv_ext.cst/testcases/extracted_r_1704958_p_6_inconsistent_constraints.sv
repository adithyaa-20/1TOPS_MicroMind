class c_1704958_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704958_6;
    c_1704958_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01zz1011zzx01z0111z1x1x1z1z1111zxxzxzzzzzxxxzxzxzzzxxxzzzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
