class c_1702985_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702985_6;
    c_1702985_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z01z1zz0zzx00z00zzzz1z1x0x001z1xzxxxxzzxzzzxzzzzzzxzzxzxzzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
