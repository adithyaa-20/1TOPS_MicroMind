class c_1701815_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701815_6;
    c_1701815_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xzz0zxxx00x0zx0x1x011z11x0xzx10zxxzzxxxzxzzxzxzzxzzzzxzzzzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
