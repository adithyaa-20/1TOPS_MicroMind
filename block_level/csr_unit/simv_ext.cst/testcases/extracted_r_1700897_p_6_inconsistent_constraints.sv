class c_1700897_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700897_6;
    c_1700897_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zxz1x1xxzxz0z0z1xx1zx1x001z1xx1xxzxxxxxzzxzzxzxzxzxzxxxzzxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
