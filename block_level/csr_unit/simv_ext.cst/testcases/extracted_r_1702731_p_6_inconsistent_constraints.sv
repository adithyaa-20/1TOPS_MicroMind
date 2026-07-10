class c_1702731_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702731_6;
    c_1702731_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1000x0xx0x11x0z00x01xx1x1011x1xxzxxxxxxxzzzzxzzxzxzxxxxxxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
