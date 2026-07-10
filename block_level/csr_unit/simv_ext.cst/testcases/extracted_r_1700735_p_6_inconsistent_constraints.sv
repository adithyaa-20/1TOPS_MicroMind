class c_1700735_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700735_6;
    c_1700735_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011z00xz1zx0zx1110z0x1zxxxzx1x0xzxxxxzxxxxzxxxzxzzxxxxxzxxxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
