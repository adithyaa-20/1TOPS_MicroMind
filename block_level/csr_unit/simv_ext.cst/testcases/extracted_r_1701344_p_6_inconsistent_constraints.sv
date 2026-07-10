class c_1701344_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701344_6;
    c_1701344_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x0z1zx01xx0x1z01010xzx0x0x010zxzxzxxzxxzzxzxzxxzzzxxzzzxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
