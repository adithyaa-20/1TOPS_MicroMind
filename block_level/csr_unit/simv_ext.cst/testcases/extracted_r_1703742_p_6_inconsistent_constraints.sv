class c_1703742_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703742_6;
    c_1703742_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1z0z001x1xxz0z01xzx1xz0zxx1xzx1zzxzxxxzxzzxxzxxxxxxzxzxxxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
