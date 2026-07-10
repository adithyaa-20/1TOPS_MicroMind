class c_1701666_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701666_6;
    c_1701666_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0zz1110xzxzxx0z0x1zx1100110zxz0xxxzxzzzzzxzxzzzxzxzxxzzzxxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
