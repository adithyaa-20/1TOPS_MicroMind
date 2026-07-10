class c_1704830_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704830_6;
    c_1704830_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz0x1zzz0x00zzzz0xzx1zxxzz1zx10zzxxxzxzzzzzxzxzxzxzzxxzzzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
