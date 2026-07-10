class c_1704500_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704500_6;
    c_1704500_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz01z0z0111zx0x10x00zzxzx11z01z1xxxxxxzzzxxxxxzzzzzxxxzzzzzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
