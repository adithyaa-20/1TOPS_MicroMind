class c_1704776_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704776_6;
    c_1704776_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x01z0z0zzx0x1zz00000001z0x1z011zzxxzxxzxzxzxxzzzxzxxzzxxxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
