class c_1704984_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704984_6;
    c_1704984_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1zx1z1000z0z0z1x1x0x11zzzzxz1xzxzzzzzxxzzzzzzxxxxxzzxxxxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
