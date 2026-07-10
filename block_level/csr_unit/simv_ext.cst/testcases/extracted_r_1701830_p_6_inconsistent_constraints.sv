class c_1701830_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701830_6;
    c_1701830_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z010x1011x01z0zzx1xzzz10x0z10z0zzxzzxxzxxxzzxxzxzzxxzzxxzxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
