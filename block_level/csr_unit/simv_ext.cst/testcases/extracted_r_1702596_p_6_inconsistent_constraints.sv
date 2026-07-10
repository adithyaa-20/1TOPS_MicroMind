class c_1702596_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702596_6;
    c_1702596_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z101z1zx1z000z11110zxx01xx01xxxzxxzzxzzxzxzzxzxzzxxzzxzzxxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
