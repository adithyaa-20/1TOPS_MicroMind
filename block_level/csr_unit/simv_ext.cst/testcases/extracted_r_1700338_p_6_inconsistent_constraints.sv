class c_1700338_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700338_6;
    c_1700338_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xxx0zzxxx10xz10xz01z1010100x11zzzzxzzzxxzzxxzzxzzzxzxzxzzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
