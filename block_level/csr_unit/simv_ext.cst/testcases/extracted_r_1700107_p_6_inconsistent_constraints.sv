class c_1700107_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700107_6;
    c_1700107_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xx0z0110x10zx1xzx0xx10xxxz111zxxxzxxzzzxxzzxzxzzzzzzxzxzzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
