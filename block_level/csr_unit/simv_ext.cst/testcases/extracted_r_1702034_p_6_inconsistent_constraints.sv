class c_1702034_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702034_6;
    c_1702034_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zx1xx00z1x111z10x0z1z110x1xzx0zzzzzxzzzzzxzzzxzxzzxxzxzzzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
