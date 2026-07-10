class c_1703537_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703537_6;
    c_1703537_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z1z0zx1x0x0x1xxzz0101xx10zzxz1xzxxxxxzxxzxzzxzxzzzzzzxzxxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
