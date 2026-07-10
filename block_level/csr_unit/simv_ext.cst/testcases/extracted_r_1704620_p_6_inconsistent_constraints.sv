class c_1704620_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704620_6;
    c_1704620_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz0x0zxxzzzz1x1x11000xzx01x00xzxzzxzzzzxzxxxxxxzxxxxxzzxxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
