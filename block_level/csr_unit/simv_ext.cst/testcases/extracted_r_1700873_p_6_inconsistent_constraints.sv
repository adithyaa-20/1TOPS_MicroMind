class c_1700873_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700873_6;
    c_1700873_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11xzx11xz101zxx1x0zzz01z0xx0001zxxxxzxxzxxzzzzzzxzxxzxzxxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
