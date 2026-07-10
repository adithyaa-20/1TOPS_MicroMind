class c_1702784_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702784_6;
    c_1702784_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z1zzz11101zx110xzz0x0zz0xzxxz0xxzxzxxxzxxzxzzxxxzxxxzzxzxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
