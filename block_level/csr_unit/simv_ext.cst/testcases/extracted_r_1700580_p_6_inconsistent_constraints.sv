class c_1700580_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700580_6;
    c_1700580_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0x0z0z1x1x11xz101z11xx01z00xzxxxxxzxzxzzzxzxzxxxxzxxxxzzxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
