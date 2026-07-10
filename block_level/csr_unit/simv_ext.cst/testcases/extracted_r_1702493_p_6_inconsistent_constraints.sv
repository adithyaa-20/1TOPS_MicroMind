class c_1702493_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702493_6;
    c_1702493_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zx1x0x1zzz10zxz101xz1z1x1x001xxzzzzzzxxzzxzxxxxxzxxxxxzxxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
