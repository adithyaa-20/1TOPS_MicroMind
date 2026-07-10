class c_1702953_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702953_6;
    c_1702953_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z1z1xxzx010001z0zx10x1xx1xx1xzzzzzxxzzxzxzxzzzxzzxzzzzzzxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
