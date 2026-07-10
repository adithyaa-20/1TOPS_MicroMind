class c_1701976_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701976_6;
    c_1701976_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx1zz0zxz1111x1zxz10zz1x10zxz100zxxzxxzzxzxxxzxzzzzzxzzzzxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
