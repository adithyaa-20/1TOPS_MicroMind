class c_1701805_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701805_6;
    c_1701805_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z1xx0zxz0zxzx0x0xx010xz0x1x0xzzxzzxxxzxzzzzxzxxzxzxzzzxxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
