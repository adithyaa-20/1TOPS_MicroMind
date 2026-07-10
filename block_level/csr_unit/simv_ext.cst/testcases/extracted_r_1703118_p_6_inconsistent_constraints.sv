class c_1703118_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703118_6;
    c_1703118_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0zz0x1x1z00zxz1x11zz01x1xz1zzxzzzxxxxxzzxxzxzzzxxxzxzxxxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
