class c_1703347_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703347_6;
    c_1703347_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x101z0111z1xx10xzx1x01z0x0011x1xzxxxxzxzzxxzzzxzzzxzxxxxxzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
