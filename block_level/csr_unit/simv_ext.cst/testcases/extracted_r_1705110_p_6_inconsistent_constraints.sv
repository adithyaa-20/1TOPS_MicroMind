class c_1705110_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705110_6;
    c_1705110_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x10xxx0x11zxz01xx1011100x0zzx1zxxxzzxxzzzzzzzzxzxzzzxxzzxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
