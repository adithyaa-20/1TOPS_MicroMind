class c_1704047_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704047_6;
    c_1704047_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1z1zx0000x110zx1xx0z1x1x01zz0zxxxxxxxzxxzxxzzzxxzzxzzzxxzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
