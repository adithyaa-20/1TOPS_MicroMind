class c_1705153_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705153_6;
    c_1705153_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx0xzxxz0zxz1z1x0101xz111x00xx0zxxxzzzxzzzxxzxxzxzzxxzxxzzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
