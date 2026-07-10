class c_1704675_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704675_6;
    c_1704675_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00xx0zxz10zzxx0z10zz110zz0xx0x0zxzxxxzzxzzzzzzzxzxxzxxxzzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
