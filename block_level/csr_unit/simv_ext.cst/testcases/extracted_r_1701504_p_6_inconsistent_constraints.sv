class c_1701504_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701504_6;
    c_1701504_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z011x001z01x1zz0zz0z101001z1xzzzxzzzzxzzxxzzzxzzxzzxzxxzxzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
