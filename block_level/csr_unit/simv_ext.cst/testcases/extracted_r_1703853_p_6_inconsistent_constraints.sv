class c_1703853_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703853_6;
    c_1703853_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1zzxz1zzx1x1z0x01x01z01xx111z1zzxzxzzxzxxzzzxzxzxzzxxxxxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
