class c_1704738_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704738_6;
    c_1704738_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x0z10zxzz110xx0z0x1x00x001zzz0zxzzzzxzzxxxzxzzzxzxzxxzzzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
