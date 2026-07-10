class c_1705079_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705079_6;
    c_1705079_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz0xx100xz0x1011x1x0x00x1101xz1zxzxzzxzzxxxxxzzzxzzzxxzzxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
