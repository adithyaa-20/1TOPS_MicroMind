class c_1704130_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704130_6;
    c_1704130_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz11xz1x1z000z0z0zzxx0z010xx01z1zzxxzxzxzzzxzxzxzxxzzzzzxxxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
