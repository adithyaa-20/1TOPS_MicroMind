class c_1703261_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703261_6;
    c_1703261_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101000x01011000zz11x10xzzzzzxzxxzzxxxzxxzzxxxzxzzzxzxzzxxxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
