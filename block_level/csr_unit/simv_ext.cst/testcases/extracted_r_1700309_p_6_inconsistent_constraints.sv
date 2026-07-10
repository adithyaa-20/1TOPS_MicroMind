class c_1700309_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700309_6;
    c_1700309_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1z00z1xz00z10x11xx10zz1x1xz100xxxzxzzxxzxzxxzzzxzxxxzxxxxxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
