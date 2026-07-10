class c_1703717_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703717_6;
    c_1703717_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx0x1xzxxz0xx0001zx11z00xz10zz0xzzzxzzzxxxxzxxxzxxzxzxxzxzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
