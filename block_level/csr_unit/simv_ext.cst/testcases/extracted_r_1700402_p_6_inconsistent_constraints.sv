class c_1700402_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700402_6;
    c_1700402_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "100x0z11zx10zxx0z10z1x1xz00x1z1zzzxzxzzxxzxxzxxzxxzxzzzzzxxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
