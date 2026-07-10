class c_1703233_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703233_6;
    c_1703233_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1111z1z1z10x0z11z101zxz0zx010101xxxzzxzzzzxxzxzzzzxxzxzxxzxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
