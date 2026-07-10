class c_1701475_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701475_6;
    c_1701475_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xzxzz0xzxx11x10000x00zx0xxzxz0zzzxxzzzxzzxxzzzzzxzzxxxzxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
