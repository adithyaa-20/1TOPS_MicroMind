class c_1704134_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704134_6;
    c_1704134_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011z1xzzxx10z101z00x1z10x10xxxzxzxzxxxxxxxzxxzxzzzzzxzxzzxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
