class c_1704661_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704661_6;
    c_1704661_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01xzx000xx0z01x10x0xxx0xzx01x1zzzzzzxxxzzzxzzxzzxzxxzxzxxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
