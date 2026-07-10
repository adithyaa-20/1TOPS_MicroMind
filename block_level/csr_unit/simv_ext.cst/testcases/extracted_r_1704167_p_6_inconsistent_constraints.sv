class c_1704167_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704167_6;
    c_1704167_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11z000000z1xxxx11x0zzzz110z0110xzzzzzzzxxzxxxxzxzzxzxzxxxxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
