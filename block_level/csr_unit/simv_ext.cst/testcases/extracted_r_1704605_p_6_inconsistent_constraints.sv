class c_1704605_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704605_6;
    c_1704605_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z0xxx10x000zx01x1x00x1x000xxz1zzzxzzzzxzxxzzxzzxxxzxzzxxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
