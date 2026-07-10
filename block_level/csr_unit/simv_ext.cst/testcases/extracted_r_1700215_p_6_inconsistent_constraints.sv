class c_1700215_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700215_6;
    c_1700215_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xx0110xzz1zx11zx10zzx0xx01100zzzxzzxzzxxxxxxzxxxzzzzzzzxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
