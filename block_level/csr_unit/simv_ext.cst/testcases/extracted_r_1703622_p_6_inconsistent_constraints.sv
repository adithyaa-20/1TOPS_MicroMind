class c_1703622_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703622_6;
    c_1703622_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x11xxzzx0z0xzz00z00zx1zzz11x00zxzzxzzxzzxxxzzzxxxzxxzzzxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
