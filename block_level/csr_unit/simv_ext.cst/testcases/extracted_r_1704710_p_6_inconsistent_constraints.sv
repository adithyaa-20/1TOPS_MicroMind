class c_1704710_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704710_6;
    c_1704710_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx00z1z1zx1xx1x11z01z11xz0x00zzzzzxzxxxxzzzzxxzxxzzxxxzxxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
