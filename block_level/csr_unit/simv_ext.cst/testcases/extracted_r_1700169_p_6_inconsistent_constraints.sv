class c_1700169_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700169_6;
    c_1700169_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xzzx1xx01z1x0zxx1z000zzx0x0x00xzzzzzzzzxxxxxxxxzxzzzxxxxzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
