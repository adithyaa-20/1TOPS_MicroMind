class c_1702561_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702561_6;
    c_1702561_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0xzz0xz11000x001zx1zxx0z1x1zxzzzxzxxxzzxxzzxzzxxzxxzxzxxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
