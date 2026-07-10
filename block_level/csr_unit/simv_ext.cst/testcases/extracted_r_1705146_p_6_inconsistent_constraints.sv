class c_1705146_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705146_6;
    c_1705146_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0x0x1111zxzz1xz1zx0z1xzzz0x000zxzzxzzzzzzzxzxxzzxzzxzxzzzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
