class c_1701573_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701573_6;
    c_1701573_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x1z1xzxzz0zx1zz11xx110x10zz0xxzxxzxxzxzxxzxzzxxxzxzzzxxzzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
