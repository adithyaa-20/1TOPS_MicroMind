class c_1704426_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704426_6;
    c_1704426_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z1x10z1xz10x1zx0xz00zz0zz01z00zzzzxzzzzzxxzzxzxxxxzzzxzxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
