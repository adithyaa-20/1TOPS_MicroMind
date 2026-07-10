class c_1704407_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704407_6;
    c_1704407_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz1101zxxxz1100xx01z1zz10x0xz00zzzzxxzzxzxxxzxxzxzxzxxxxzxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
