class c_1702460_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702460_6;
    c_1702460_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz10z0z0z0x01x1x1z0100000zzx00zxzxzzzxxzxzxzxzxxzxxxxxzzxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
