class c_1700113_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700113_6;
    c_1700113_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1000xz110zz1z10zzx1xxz0xz1110110xzxzxxxxzzzzxxxzxzxxxzxzzzxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
