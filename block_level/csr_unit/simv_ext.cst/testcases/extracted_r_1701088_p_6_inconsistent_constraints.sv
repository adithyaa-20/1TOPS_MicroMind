class c_1701088_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701088_6;
    c_1701088_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1010xz10zx10zz0xz0xz0zxxxx0zzzzzzxzxzxxzzzzzzzzxzzzzzxzzxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
