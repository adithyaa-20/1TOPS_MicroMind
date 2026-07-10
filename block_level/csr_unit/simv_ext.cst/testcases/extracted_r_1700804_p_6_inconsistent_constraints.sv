class c_1700804_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700804_6;
    c_1700804_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1101011zx0zxxz0xzz0xz1z1x1x0000zxzzxzxxxzzxxxxzxzzxzzxzxzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
