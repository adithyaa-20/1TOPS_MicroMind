class c_1702524_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702524_6;
    c_1702524_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx100z10100000xzz1x1x1000z0xx10zxxzxxzxzzzxzxxzxzzzzxzxxxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
