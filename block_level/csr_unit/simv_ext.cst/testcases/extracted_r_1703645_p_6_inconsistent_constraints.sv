class c_1703645_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703645_6;
    c_1703645_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x100x01z11z00x0xxz1z101xxx11zzxzzzxxxxzzxzzxxzzxxxxzxxxzxxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
