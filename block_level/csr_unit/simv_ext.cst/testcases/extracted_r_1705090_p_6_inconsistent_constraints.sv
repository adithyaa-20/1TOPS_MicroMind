class c_1705090_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705090_6;
    c_1705090_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xzx1xz00z1x1z1xxzx1z11x1z00x10zzzzxzxxzzzzxzzxzzxxzzxzxxzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
