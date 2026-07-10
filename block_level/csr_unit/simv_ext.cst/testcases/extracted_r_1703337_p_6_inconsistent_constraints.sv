class c_1703337_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703337_6;
    c_1703337_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0z1xzzx0110z1zx1z1x1xz01zxz010zxzzxzzzzzzxzxxzzxzzxxzxzxxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
