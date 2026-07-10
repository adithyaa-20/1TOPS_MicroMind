class c_1702341_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702341_6;
    c_1702341_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z00zx0x1xx0zzzx01x01xx1z101x01xxzzxzzxzzzzxzxzzzzxzzxzxzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
