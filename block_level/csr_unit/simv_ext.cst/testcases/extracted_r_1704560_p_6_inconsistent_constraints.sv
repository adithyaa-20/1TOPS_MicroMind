class c_1704560_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704560_6;
    c_1704560_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz0x0z11x00zxzxz0x0x110z00x1zx1xzzzxxxxzzxzzzxzzzxzzxzzzzxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
