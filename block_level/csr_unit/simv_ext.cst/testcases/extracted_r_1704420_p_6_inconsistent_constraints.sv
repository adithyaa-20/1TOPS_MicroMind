class c_1704420_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704420_6;
    c_1704420_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011x0xx00z1z0z0x00x011zxzx00x1x0zxzxxxxzzxxzzxxxxxzxxxxxxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
