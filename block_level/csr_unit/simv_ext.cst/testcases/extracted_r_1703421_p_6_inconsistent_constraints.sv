class c_1703421_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703421_6;
    c_1703421_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10zxz1011000x11x0zx1z1xx0x0x0z11xzzzzxxxxxxxzzzzzzxzzzzzzxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
