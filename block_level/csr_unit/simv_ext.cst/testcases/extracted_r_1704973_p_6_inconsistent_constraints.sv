class c_1704973_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704973_6;
    c_1704973_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1zx0010xz1x1x10zxxx011zxz110z11xxzxxxzxxxxxxxzzxzzzxxxzzxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
