class c_1704523_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704523_6;
    c_1704523_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "010x1z0x1xx0x01z111zzxz01zxx0z1xxxzzzzxzxxxxxzxzxzxzzzzzxzxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
