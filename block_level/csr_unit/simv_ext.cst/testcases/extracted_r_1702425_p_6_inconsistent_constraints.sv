class c_1702425_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702425_6;
    c_1702425_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzzx1x10x01zzz11xzz1zxx01z0x00xxzzzxxxxzxzzxzxxzxxzxzzxzzxxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
