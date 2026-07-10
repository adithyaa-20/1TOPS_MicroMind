class c_1703825_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703825_6;
    c_1703825_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx00zx0010x1x010zx1x0z1xz0xzx001xzxzxxzxzzzxxzxzxzxzxxzzxzzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
