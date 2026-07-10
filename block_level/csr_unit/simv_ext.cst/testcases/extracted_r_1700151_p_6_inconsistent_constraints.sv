class c_1700151_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700151_6;
    c_1700151_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xzx0011z1xx1001z10z0z1xzx11x01zxzxzxzzxxzxxzzxxxxxxzzxxzxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
