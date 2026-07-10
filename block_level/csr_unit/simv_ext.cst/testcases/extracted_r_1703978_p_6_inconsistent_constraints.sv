class c_1703978_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703978_6;
    c_1703978_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zzx0zz0z10x0zxz000z1z1x0z0x1zx0xxxzzxxxxzzzzxxxxxxzzzzxxzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
