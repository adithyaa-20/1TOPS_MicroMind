class c_1704713_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704713_6;
    c_1704713_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1xx1zx0zx1z0zx1x10x0z11zx00zxx1zxzxxzzzxxxxzzzzxxzxzxxzzxxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
