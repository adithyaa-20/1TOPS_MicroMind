class c_1703773_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703773_6;
    c_1703773_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10x00x0z1xxz0101xxzx00011zz0101xzxzzxxzzxzxxzzzzxzxzxzxzzxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
