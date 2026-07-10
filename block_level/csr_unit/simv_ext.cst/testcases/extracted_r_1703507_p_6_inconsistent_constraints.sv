class c_1703507_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703507_6;
    c_1703507_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0zx1zxx1x00x11x1xz101x00zzxx0xzxzxxxxzzxzxzzxxzxxxxzxxxxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
