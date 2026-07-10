class c_1704804_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704804_6;
    c_1704804_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z100111x0111x00x0xzx0zzz0x1z10zzxxxzzzxzxxxxxxzzzzzxxxzxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
