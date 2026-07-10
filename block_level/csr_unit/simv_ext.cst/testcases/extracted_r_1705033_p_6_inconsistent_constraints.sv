class c_1705033_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705033_6;
    c_1705033_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxxz00x10zxz0x010x0xx0xz1zxx00zxzxzxzxxxxzxzxzxzxzxzzxxzzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
