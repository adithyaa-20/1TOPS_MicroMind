class c_1701113_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701113_6;
    c_1701113_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx11x101zz00z1xz11zx1z100z0xx10zzzxzxxxzxzzxzzzzzxzxzxxzxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
