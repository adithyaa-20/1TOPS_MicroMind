class c_1703038_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703038_6;
    c_1703038_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz0zz01z111x0xxx0z1z01z0x100xz0xxzzzzzzxzzxxzzxxzzxzzzzzzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
