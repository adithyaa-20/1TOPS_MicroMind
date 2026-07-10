class c_1704561_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704561_6;
    c_1704561_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001x1z1x10z0zx0xz000z0011111x1z0xzzxxzxxxzxzxzzxxzxxzzzxxzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
