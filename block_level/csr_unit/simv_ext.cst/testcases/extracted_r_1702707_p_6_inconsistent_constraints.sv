class c_1702707_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702707_6;
    c_1702707_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1xzz0100zxxzx0x0z0x0zzzxz0x110xzzzzxxzxzzzzxxzzxzzxxzxzxzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
