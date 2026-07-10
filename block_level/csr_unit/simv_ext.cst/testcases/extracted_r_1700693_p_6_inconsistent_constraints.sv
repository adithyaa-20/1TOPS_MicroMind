class c_1700693_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700693_6;
    c_1700693_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xx1011101x000xxx0x011zx000zzx1xxzzxxzxzzxxzzzzxxxxxzzxxzzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
