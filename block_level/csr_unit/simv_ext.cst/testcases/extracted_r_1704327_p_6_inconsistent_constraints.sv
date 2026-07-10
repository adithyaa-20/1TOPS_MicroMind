class c_1704327_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704327_6;
    c_1704327_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz100x01xxxzzzx011z1xzxx11x00xxxxxxxzxzzxzzxzzxzxzzxzzzxzzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
