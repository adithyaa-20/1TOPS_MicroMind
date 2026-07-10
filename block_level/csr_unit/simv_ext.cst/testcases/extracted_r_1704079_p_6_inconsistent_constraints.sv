class c_1704079_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704079_6;
    c_1704079_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11z1xzz0xz1zx00x1zzz1xz0xx1zzzzxzxzzzzxxxzxzxxxzzzzxxxxzzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
