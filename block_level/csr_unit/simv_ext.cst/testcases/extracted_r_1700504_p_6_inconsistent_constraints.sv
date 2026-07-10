class c_1700504_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700504_6;
    c_1700504_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101xxx1zx1z1xx1z1zxz1xzxz0zxxzzzzzxxzzxzzxxxzxxzxzzxzzzxxxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
