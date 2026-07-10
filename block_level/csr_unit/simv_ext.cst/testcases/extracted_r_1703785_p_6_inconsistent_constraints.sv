class c_1703785_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703785_6;
    c_1703785_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01z1zxx01zz1z01z1zx0zzx1zxxx1z10zzzxxxzzzxzxxzxzxzxxzxzzzxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
