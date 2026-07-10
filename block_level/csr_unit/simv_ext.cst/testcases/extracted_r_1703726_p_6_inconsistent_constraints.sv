class c_1703726_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703726_6;
    c_1703726_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1x010zx1zxx11z01zz101x1zx111z0xxxxzzzxzzzzxzxzxxzzxxzxxzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
