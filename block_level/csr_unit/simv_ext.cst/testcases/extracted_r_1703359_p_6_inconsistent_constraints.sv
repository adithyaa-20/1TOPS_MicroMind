class c_1703359_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703359_6;
    c_1703359_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z101x00zx1z1z11z0z1x0xxxz0zxz1x1xxzxzzzzzxxzxzzzzzxzzzzxxzxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
