class c_1703418_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703418_6;
    c_1703418_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z1zxzx1xz1x0xzz010111x1z110x11xxzxzzzxxzzzxzzxxxxxzzxxxxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
