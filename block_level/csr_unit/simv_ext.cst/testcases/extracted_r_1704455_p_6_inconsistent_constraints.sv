class c_1704455_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704455_6;
    c_1704455_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx00zz0zz1001z1z1x0xz0x1z11zx001zxzzxxxxxxzzxxxxxzzxxzzxzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
