class c_1703055_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703055_6;
    c_1703055_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z0z101zzzz1xx0zz1zx1x1zzxzx0zxxzxzzzzxzxzzzzxzxxzxzzzzzxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
