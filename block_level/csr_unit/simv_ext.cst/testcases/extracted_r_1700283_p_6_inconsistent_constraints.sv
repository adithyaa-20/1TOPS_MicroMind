class c_1700283_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700283_6;
    c_1700283_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxx1z1xz0z1zzxzzx000z00000xz00xzxzzzxxxxxxzxxxxzzzzzzxzxzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
