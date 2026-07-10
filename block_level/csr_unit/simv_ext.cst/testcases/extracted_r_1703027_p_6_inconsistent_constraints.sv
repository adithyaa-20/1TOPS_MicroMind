class c_1703027_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703027_6;
    c_1703027_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01110zxx1x110z0001x1x100x001z1zxxxxxxxzzzzzzzzzzzzzxxzxzzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
