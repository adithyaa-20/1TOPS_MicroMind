class c_1704874_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704874_6;
    c_1704874_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001xx1100zzx01z1110x0xz00x1zxxxzxxxzxzzzxzxxxzzxxzxzxzxzzxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
