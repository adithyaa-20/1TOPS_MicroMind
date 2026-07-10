class c_1700101_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700101_6;
    c_1700101_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0zxx0z110zx1xz0xx11xzz00zz01z00zzxxzzzxxzzxzzzxzzxzxzzzxzxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
