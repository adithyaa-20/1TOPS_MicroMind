class c_1705025_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705025_6;
    c_1705025_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01z010xx0x0zzx010110zx10zx01111xzxzxxxzzzxxxxxzzxzzxzxxzxzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
