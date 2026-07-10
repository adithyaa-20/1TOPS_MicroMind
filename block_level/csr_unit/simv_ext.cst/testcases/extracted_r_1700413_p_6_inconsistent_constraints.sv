class c_1700413_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700413_6;
    c_1700413_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z01z10x00xxxx0x10111z1x0z0xzz1zzxxxzxzxxxzzzzzzzxzzxxzxzxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
