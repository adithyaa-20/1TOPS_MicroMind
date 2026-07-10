class c_1704246_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704246_6;
    c_1704246_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1zzxz11zzxz1011z000z11xxz0xz1xzzzxxzzzzzxxxxxzzxxxzzxxzzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
