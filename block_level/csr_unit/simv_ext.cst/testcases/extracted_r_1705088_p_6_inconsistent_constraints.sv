class c_1705088_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705088_6;
    c_1705088_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1z10zz0011xz1zxzxzz0x00x1zzx1zzzzxxzxxxxzzzzzxxxxzzxzzzxxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
