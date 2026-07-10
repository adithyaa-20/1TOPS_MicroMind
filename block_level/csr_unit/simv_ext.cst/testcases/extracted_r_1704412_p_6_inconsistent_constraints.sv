class c_1704412_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704412_6;
    c_1704412_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0000000z01zx1x0zx100zxx00xz010xzxxxzxzxzzxzxzzzzxzxxxzxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
