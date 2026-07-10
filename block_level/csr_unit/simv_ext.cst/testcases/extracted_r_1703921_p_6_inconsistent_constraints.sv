class c_1703921_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703921_6;
    c_1703921_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x101110z1xzz010zz0zz1x100010xzzzzxzzxzxxzxzzxzxzxxzzzzxzxxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
