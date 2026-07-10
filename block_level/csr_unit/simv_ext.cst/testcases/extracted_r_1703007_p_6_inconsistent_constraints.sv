class c_1703007_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703007_6;
    c_1703007_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00x0zx11zzx0x01xzzzx11xx1z1zzxx0xzzzxxxzxxxxxxzzzzzzzzxzxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
