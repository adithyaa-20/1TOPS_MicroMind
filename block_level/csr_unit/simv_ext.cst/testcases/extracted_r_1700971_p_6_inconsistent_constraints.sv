class c_1700971_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700971_6;
    c_1700971_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx00zx10xzzzx11xxz0x0zx11xz0xx0xxxxzxxzxxxxxxzzxxxzzzzxxxxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
