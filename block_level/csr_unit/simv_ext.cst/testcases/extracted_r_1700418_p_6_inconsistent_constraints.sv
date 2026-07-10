class c_1700418_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700418_6;
    c_1700418_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0zx0z101x10x0zxzxz0zz10zz0x001xzzzzxxzxzzzxxzxzxzxxzzzxzzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
