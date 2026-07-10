class c_1701124_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701124_6;
    c_1701124_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xzz011zxx01xx01z0x110zx010x0xxzxzzxxxxzzzxxzzxxxzxxzzxxxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
