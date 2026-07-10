class c_1702834_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702834_6;
    c_1702834_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x10zx1xzx1xxx1z11x1xzz10100z110xzzxzzxxzzzxzxxxxxzzxzxzxxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
