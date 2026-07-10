class c_1704816_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704816_6;
    c_1704816_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01100z01x00z101x1100zx00zzx10000xxzzzxzzzzxxxxxzxzzzxzzzxxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
