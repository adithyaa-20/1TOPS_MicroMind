class c_1703916_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703916_6;
    c_1703916_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z001zx0001z01zzx0011110xx1z01z0zzxxzxzxxzxxxzzxxxzzzzxzxzxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
