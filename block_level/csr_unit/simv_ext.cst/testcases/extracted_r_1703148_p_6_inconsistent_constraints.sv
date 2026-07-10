class c_1703148_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703148_6;
    c_1703148_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz10000x1x0zz1x00xx10x0z01000zxzzxxzxzzzxzxxxxxxxzxxzxxxxzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
