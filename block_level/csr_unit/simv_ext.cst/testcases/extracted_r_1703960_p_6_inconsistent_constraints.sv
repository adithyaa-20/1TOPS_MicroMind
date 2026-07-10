class c_1703960_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703960_6;
    c_1703960_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz001zzx00101zz00001z0x100z1zz1zxxxzzzxxxxxxxzzxxxxzzzxxzxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
