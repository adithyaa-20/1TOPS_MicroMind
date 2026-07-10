class c_1700848_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700848_6;
    c_1700848_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00x110x1xzzxzxxxzx0z10x1z1x1110xxxzzzxzxxzxxzzxzzxxxxxxzzxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
