class c_1705073_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705073_6;
    c_1705073_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1011100z11x01x01z1111zzxxx01z0zxxzzzzxzzxzzxxzzxzzzxzxxxxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
