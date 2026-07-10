class c_1704197_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704197_6;
    c_1704197_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0x000z1xxxzx01xxx11x1z00x0x100xxzxzzxzzxzxzzxxxxzxxzxzzxzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
